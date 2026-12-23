// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $ChildrenTable extends Children with TableInfo<$ChildrenTable, Child> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChildrenTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> createdAt =
      GeneratedColumn<int>(
        'created_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($ChildrenTable.$convertercreatedAt);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> updatedAt =
      GeneratedColumn<int>(
        'updated_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($ChildrenTable.$converterupdatedAt);
  static const VerificationMeta _revisionMeta = const VerificationMeta(
    'revision',
  );
  @override
  late final GeneratedColumn<int> revision = GeneratedColumn<int>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, int> deletedAt =
      GeneratedColumn<int>(
        'deleted_at',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($ChildrenTable.$converterdeletedAtn);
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
  late final GeneratedColumnWithTypeConverter<Day, String> birthDate =
      GeneratedColumn<String>(
        'birth_date',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Day>($ChildrenTable.$converterbirthDate);
  static const VerificationMeta _variantMeta = const VerificationMeta(
    'variant',
  );
  @override
  late final GeneratedColumn<String> variant = GeneratedColumn<String>(
    'variant',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _avatarColorMeta = const VerificationMeta(
    'avatarColor',
  );
  @override
  late final GeneratedColumn<int> avatarColor = GeneratedColumn<int>(
    'avatar_color',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Answer?, String> epilepsy =
      GeneratedColumn<String>(
        'epilepsy',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<Answer?>($ChildrenTable.$converterepilepsyn);
  static const VerificationMeta _qtcMsMeta = const VerificationMeta('qtcMs');
  @override
  late final GeneratedColumn<int> qtcMs = GeneratedColumn<int>(
    'qtc_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Day?, String> qtcDate =
      GeneratedColumn<String>(
        'qtc_date',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<Day?>($ChildrenTable.$converterqtcDaten);
  @override
  late final GeneratedColumnWithTypeConverter<Answer?, String> apnea =
      GeneratedColumn<String>(
        'apnea',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<Answer?>($ChildrenTable.$converterapnean);
  static const VerificationMeta _anaesthesiaMeta = const VerificationMeta(
    'anaesthesia',
  );
  @override
  late final GeneratedColumn<String> anaesthesia = GeneratedColumn<String>(
    'anaesthesia',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _allergiesMeta = const VerificationMeta(
    'allergies',
  );
  @override
  late final GeneratedColumn<String> allergies = GeneratedColumn<String>(
    'allergies',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _contactsMeta = const VerificationMeta(
    'contacts',
  );
  @override
  late final GeneratedColumn<String> contacts = GeneratedColumn<String>(
    'contacts',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _doctorPlanMeta = const VerificationMeta(
    'doctorPlan',
  );
  @override
  late final GeneratedColumn<String> doctorPlan = GeneratedColumn<String>(
    'doctor_plan',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<String>?, String>
  selectedFactors = GeneratedColumn<String>(
    'selected_factors',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<List<String>?>($ChildrenTable.$converterselectedFactorsn);
  @override
  late final GeneratedColumnWithTypeConverter<ChildOrigin, String> origin =
      GeneratedColumn<String>(
        'origin',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('own'),
      ).withConverter<ChildOrigin>($ChildrenTable.$converterorigin);
  @override
  late final GeneratedColumnWithTypeConverter<Day?, String> archiveDate =
      GeneratedColumn<String>(
        'archive_date',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<Day?>($ChildrenTable.$converterarchiveDaten);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, int>
  consentConfirmedAt = GeneratedColumn<int>(
    'consent_confirmed_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  ).withConverter<DateTime?>($ChildrenTable.$converterconsentConfirmedAtn);
  static const VerificationMeta _usualEpisodeMeta = const VerificationMeta(
    'usualEpisode',
  );
  @override
  late final GeneratedColumn<String> usualEpisode = GeneratedColumn<String>(
    'usual_episode',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _calmingMeta = const VerificationMeta(
    'calming',
  );
  @override
  late final GeneratedColumn<String> calming = GeneratedColumn<String>(
    'calming',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _feedingMeta = const VerificationMeta(
    'feeding',
  );
  @override
  late final GeneratedColumn<String> feeding = GeneratedColumn<String>(
    'feeding',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<String>, String>
  enabledDetails = GeneratedColumn<String>(
    'enabled_details',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  ).withConverter<List<String>>($ChildrenTable.$converterenabledDetails);
  static const VerificationMeta _doNotGiveMeta = const VerificationMeta(
    'doNotGive',
  );
  @override
  late final GeneratedColumn<String> doNotGive = GeneratedColumn<String>(
    'do_not_give',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<EmergencyContact>, String>
  contactList = GeneratedColumn<String>(
    'contact_list',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  ).withConverter<List<EmergencyContact>>($ChildrenTable.$convertercontactList);
  @override
  late final GeneratedColumnWithTypeConverter<Day?, String>
  doctorPlanChangedOn = GeneratedColumn<String>(
    'doctor_plan_changed_on',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<Day?>($ChildrenTable.$converterdoctorPlanChangedOnn);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    revision,
    deviceId,
    author,
    deletedAt,
    name,
    birthDate,
    variant,
    avatarColor,
    epilepsy,
    qtcMs,
    qtcDate,
    apnea,
    anaesthesia,
    allergies,
    contacts,
    doctorPlan,
    selectedFactors,
    origin,
    archiveDate,
    consentConfirmedAt,
    usualEpisode,
    calming,
    feeding,
    enabledDetails,
    doNotGive,
    contactList,
    doctorPlanChangedOn,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'children';
  @override
  VerificationContext validateIntegrity(
    Insertable<Child> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('revision')) {
      context.handle(
        _revisionMeta,
        revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta),
      );
    } else if (isInserting) {
      context.missing(_revisionMeta);
    }
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
    }
    if (data.containsKey('author')) {
      context.handle(
        _authorMeta,
        author.isAcceptableOrUnknown(data['author']!, _authorMeta),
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
    if (data.containsKey('variant')) {
      context.handle(
        _variantMeta,
        variant.isAcceptableOrUnknown(data['variant']!, _variantMeta),
      );
    }
    if (data.containsKey('avatar_color')) {
      context.handle(
        _avatarColorMeta,
        avatarColor.isAcceptableOrUnknown(
          data['avatar_color']!,
          _avatarColorMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_avatarColorMeta);
    }
    if (data.containsKey('qtc_ms')) {
      context.handle(
        _qtcMsMeta,
        qtcMs.isAcceptableOrUnknown(data['qtc_ms']!, _qtcMsMeta),
      );
    }
    if (data.containsKey('anaesthesia')) {
      context.handle(
        _anaesthesiaMeta,
        anaesthesia.isAcceptableOrUnknown(
          data['anaesthesia']!,
          _anaesthesiaMeta,
        ),
      );
    }
    if (data.containsKey('allergies')) {
      context.handle(
        _allergiesMeta,
        allergies.isAcceptableOrUnknown(data['allergies']!, _allergiesMeta),
      );
    }
    if (data.containsKey('contacts')) {
      context.handle(
        _contactsMeta,
        contacts.isAcceptableOrUnknown(data['contacts']!, _contactsMeta),
      );
    }
    if (data.containsKey('doctor_plan')) {
      context.handle(
        _doctorPlanMeta,
        doctorPlan.isAcceptableOrUnknown(data['doctor_plan']!, _doctorPlanMeta),
      );
    }
    if (data.containsKey('usual_episode')) {
      context.handle(
        _usualEpisodeMeta,
        usualEpisode.isAcceptableOrUnknown(
          data['usual_episode']!,
          _usualEpisodeMeta,
        ),
      );
    }
    if (data.containsKey('calming')) {
      context.handle(
        _calmingMeta,
        calming.isAcceptableOrUnknown(data['calming']!, _calmingMeta),
      );
    }
    if (data.containsKey('feeding')) {
      context.handle(
        _feedingMeta,
        feeding.isAcceptableOrUnknown(data['feeding']!, _feedingMeta),
      );
    }
    if (data.containsKey('do_not_give')) {
      context.handle(
        _doNotGiveMeta,
        doNotGive.isAcceptableOrUnknown(data['do_not_give']!, _doNotGiveMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Child map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Child(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: $ChildrenTable.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}created_at'],
        )!,
      ),
      updatedAt: $ChildrenTable.$converterupdatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}updated_at'],
        )!,
      ),
      revision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}revision'],
      )!,
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      )!,
      author: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author'],
      ),
      deletedAt: $ChildrenTable.$converterdeletedAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}deleted_at'],
        ),
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      birthDate: $ChildrenTable.$converterbirthDate.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}birth_date'],
        )!,
      ),
      variant: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}variant'],
      ),
      avatarColor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}avatar_color'],
      )!,
      epilepsy: $ChildrenTable.$converterepilepsyn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}epilepsy'],
        ),
      ),
      qtcMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}qtc_ms'],
      ),
      qtcDate: $ChildrenTable.$converterqtcDaten.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}qtc_date'],
        ),
      ),
      apnea: $ChildrenTable.$converterapnean.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}apnea'],
        ),
      ),
      anaesthesia: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}anaesthesia'],
      ),
      allergies: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}allergies'],
      ),
      contacts: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}contacts'],
      ),
      doctorPlan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}doctor_plan'],
      ),
      selectedFactors: $ChildrenTable.$converterselectedFactorsn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}selected_factors'],
        ),
      ),
      origin: $ChildrenTable.$converterorigin.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}origin'],
        )!,
      ),
      archiveDate: $ChildrenTable.$converterarchiveDaten.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}archive_date'],
        ),
      ),
      consentConfirmedAt: $ChildrenTable.$converterconsentConfirmedAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}consent_confirmed_at'],
        ),
      ),
      usualEpisode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}usual_episode'],
      ),
      calming: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}calming'],
      ),
      feeding: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}feeding'],
      ),
      enabledDetails: $ChildrenTable.$converterenabledDetails.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}enabled_details'],
        )!,
      ),
      doNotGive: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}do_not_give'],
      ),
      contactList: $ChildrenTable.$convertercontactList.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}contact_list'],
        )!,
      ),
      doctorPlanChangedOn: $ChildrenTable.$converterdoctorPlanChangedOnn
          .fromSql(
            attachedDatabase.typeMapping.read(
              DriftSqlType.string,
              data['${effectivePrefix}doctor_plan_changed_on'],
            ),
          ),
    );
  }

  @override
  $ChildrenTable createAlias(String alias) {
    return $ChildrenTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $convertercreatedAt =
      const UtcConverter();
  static TypeConverter<DateTime, int> $converterupdatedAt =
      const UtcConverter();
  static TypeConverter<DateTime, int> $converterdeletedAt =
      const UtcConverter();
  static TypeConverter<DateTime?, int?> $converterdeletedAtn =
      NullAwareTypeConverter.wrap($converterdeletedAt);
  static TypeConverter<Day, String> $converterbirthDate = const DayConverter();
  static JsonTypeConverter2<Answer, String, String> $converterepilepsy =
      const EnumNameConverter<Answer>(Answer.values);
  static JsonTypeConverter2<Answer?, String?, String?> $converterepilepsyn =
      JsonTypeConverter2.asNullable($converterepilepsy);
  static TypeConverter<Day, String> $converterqtcDate = const DayConverter();
  static TypeConverter<Day?, String?> $converterqtcDaten =
      NullAwareTypeConverter.wrap($converterqtcDate);
  static JsonTypeConverter2<Answer, String, String> $converterapnea =
      const EnumNameConverter<Answer>(Answer.values);
  static JsonTypeConverter2<Answer?, String?, String?> $converterapnean =
      JsonTypeConverter2.asNullable($converterapnea);
  static TypeConverter<List<String>, String> $converterselectedFactors =
      const StringsConverter();
  static TypeConverter<List<String>?, String?> $converterselectedFactorsn =
      NullAwareTypeConverter.wrap($converterselectedFactors);
  static JsonTypeConverter2<ChildOrigin, String, String> $converterorigin =
      const EnumNameConverter<ChildOrigin>(ChildOrigin.values);
  static TypeConverter<Day, String> $converterarchiveDate =
      const DayConverter();
  static TypeConverter<Day?, String?> $converterarchiveDaten =
      NullAwareTypeConverter.wrap($converterarchiveDate);
  static TypeConverter<DateTime, int> $converterconsentConfirmedAt =
      const UtcConverter();
  static TypeConverter<DateTime?, int?> $converterconsentConfirmedAtn =
      NullAwareTypeConverter.wrap($converterconsentConfirmedAt);
  static TypeConverter<List<String>, String> $converterenabledDetails =
      const StringsConverter();
  static TypeConverter<List<EmergencyContact>, String> $convertercontactList =
      const ContactsConverter();
  static TypeConverter<Day, String> $converterdoctorPlanChangedOn =
      const DayConverter();
  static TypeConverter<Day?, String?> $converterdoctorPlanChangedOnn =
      NullAwareTypeConverter.wrap($converterdoctorPlanChangedOn);
}

class ChildrenCompanion extends UpdateCompanion<Child> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> revision;
  final Value<String> deviceId;
  final Value<String?> author;
  final Value<DateTime?> deletedAt;
  final Value<String> name;
  final Value<Day> birthDate;
  final Value<String?> variant;
  final Value<int> avatarColor;
  final Value<Answer?> epilepsy;
  final Value<int?> qtcMs;
  final Value<Day?> qtcDate;
  final Value<Answer?> apnea;
  final Value<String?> anaesthesia;
  final Value<String?> allergies;
  final Value<String?> contacts;
  final Value<String?> doctorPlan;
  final Value<List<String>?> selectedFactors;
  final Value<ChildOrigin> origin;
  final Value<Day?> archiveDate;
  final Value<DateTime?> consentConfirmedAt;
  final Value<String?> usualEpisode;
  final Value<String?> calming;
  final Value<String?> feeding;
  final Value<List<String>> enabledDetails;
  final Value<String?> doNotGive;
  final Value<List<EmergencyContact>> contactList;
  final Value<Day?> doctorPlanChangedOn;
  final Value<int> rowid;
  const ChildrenCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.revision = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.author = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.name = const Value.absent(),
    this.birthDate = const Value.absent(),
    this.variant = const Value.absent(),
    this.avatarColor = const Value.absent(),
    this.epilepsy = const Value.absent(),
    this.qtcMs = const Value.absent(),
    this.qtcDate = const Value.absent(),
    this.apnea = const Value.absent(),
    this.anaesthesia = const Value.absent(),
    this.allergies = const Value.absent(),
    this.contacts = const Value.absent(),
    this.doctorPlan = const Value.absent(),
    this.selectedFactors = const Value.absent(),
    this.origin = const Value.absent(),
    this.archiveDate = const Value.absent(),
    this.consentConfirmedAt = const Value.absent(),
    this.usualEpisode = const Value.absent(),
    this.calming = const Value.absent(),
    this.feeding = const Value.absent(),
    this.enabledDetails = const Value.absent(),
    this.doNotGive = const Value.absent(),
    this.contactList = const Value.absent(),
    this.doctorPlanChangedOn = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ChildrenCompanion.insert({
    required String id,
    required DateTime createdAt,
    required DateTime updatedAt,
    required int revision,
    required String deviceId,
    this.author = const Value.absent(),
    this.deletedAt = const Value.absent(),
    required String name,
    required Day birthDate,
    this.variant = const Value.absent(),
    required int avatarColor,
    this.epilepsy = const Value.absent(),
    this.qtcMs = const Value.absent(),
    this.qtcDate = const Value.absent(),
    this.apnea = const Value.absent(),
    this.anaesthesia = const Value.absent(),
    this.allergies = const Value.absent(),
    this.contacts = const Value.absent(),
    this.doctorPlan = const Value.absent(),
    this.selectedFactors = const Value.absent(),
    this.origin = const Value.absent(),
    this.archiveDate = const Value.absent(),
    this.consentConfirmedAt = const Value.absent(),
    this.usualEpisode = const Value.absent(),
    this.calming = const Value.absent(),
    this.feeding = const Value.absent(),
    this.enabledDetails = const Value.absent(),
    this.doNotGive = const Value.absent(),
    this.contactList = const Value.absent(),
    this.doctorPlanChangedOn = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       revision = Value(revision),
       deviceId = Value(deviceId),
       name = Value(name),
       birthDate = Value(birthDate),
       avatarColor = Value(avatarColor);
  static Insertable<Child> custom({
    Expression<String>? id,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? revision,
    Expression<String>? deviceId,
    Expression<String>? author,
    Expression<int>? deletedAt,
    Expression<String>? name,
    Expression<String>? birthDate,
    Expression<String>? variant,
    Expression<int>? avatarColor,
    Expression<String>? epilepsy,
    Expression<int>? qtcMs,
    Expression<String>? qtcDate,
    Expression<String>? apnea,
    Expression<String>? anaesthesia,
    Expression<String>? allergies,
    Expression<String>? contacts,
    Expression<String>? doctorPlan,
    Expression<String>? selectedFactors,
    Expression<String>? origin,
    Expression<String>? archiveDate,
    Expression<int>? consentConfirmedAt,
    Expression<String>? usualEpisode,
    Expression<String>? calming,
    Expression<String>? feeding,
    Expression<String>? enabledDetails,
    Expression<String>? doNotGive,
    Expression<String>? contactList,
    Expression<String>? doctorPlanChangedOn,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (revision != null) 'revision': revision,
      if (deviceId != null) 'device_id': deviceId,
      if (author != null) 'author': author,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (name != null) 'name': name,
      if (birthDate != null) 'birth_date': birthDate,
      if (variant != null) 'variant': variant,
      if (avatarColor != null) 'avatar_color': avatarColor,
      if (epilepsy != null) 'epilepsy': epilepsy,
      if (qtcMs != null) 'qtc_ms': qtcMs,
      if (qtcDate != null) 'qtc_date': qtcDate,
      if (apnea != null) 'apnea': apnea,
      if (anaesthesia != null) 'anaesthesia': anaesthesia,
      if (allergies != null) 'allergies': allergies,
      if (contacts != null) 'contacts': contacts,
      if (doctorPlan != null) 'doctor_plan': doctorPlan,
      if (selectedFactors != null) 'selected_factors': selectedFactors,
      if (origin != null) 'origin': origin,
      if (archiveDate != null) 'archive_date': archiveDate,
      if (consentConfirmedAt != null)
        'consent_confirmed_at': consentConfirmedAt,
      if (usualEpisode != null) 'usual_episode': usualEpisode,
      if (calming != null) 'calming': calming,
      if (feeding != null) 'feeding': feeding,
      if (enabledDetails != null) 'enabled_details': enabledDetails,
      if (doNotGive != null) 'do_not_give': doNotGive,
      if (contactList != null) 'contact_list': contactList,
      if (doctorPlanChangedOn != null)
        'doctor_plan_changed_on': doctorPlanChangedOn,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ChildrenCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? revision,
    Value<String>? deviceId,
    Value<String?>? author,
    Value<DateTime?>? deletedAt,
    Value<String>? name,
    Value<Day>? birthDate,
    Value<String?>? variant,
    Value<int>? avatarColor,
    Value<Answer?>? epilepsy,
    Value<int?>? qtcMs,
    Value<Day?>? qtcDate,
    Value<Answer?>? apnea,
    Value<String?>? anaesthesia,
    Value<String?>? allergies,
    Value<String?>? contacts,
    Value<String?>? doctorPlan,
    Value<List<String>?>? selectedFactors,
    Value<ChildOrigin>? origin,
    Value<Day?>? archiveDate,
    Value<DateTime?>? consentConfirmedAt,
    Value<String?>? usualEpisode,
    Value<String?>? calming,
    Value<String?>? feeding,
    Value<List<String>>? enabledDetails,
    Value<String?>? doNotGive,
    Value<List<EmergencyContact>>? contactList,
    Value<Day?>? doctorPlanChangedOn,
    Value<int>? rowid,
  }) {
    return ChildrenCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      revision: revision ?? this.revision,
      deviceId: deviceId ?? this.deviceId,
      author: author ?? this.author,
      deletedAt: deletedAt ?? this.deletedAt,
      name: name ?? this.name,
      birthDate: birthDate ?? this.birthDate,
      variant: variant ?? this.variant,
      avatarColor: avatarColor ?? this.avatarColor,
      epilepsy: epilepsy ?? this.epilepsy,
      qtcMs: qtcMs ?? this.qtcMs,
      qtcDate: qtcDate ?? this.qtcDate,
      apnea: apnea ?? this.apnea,
      anaesthesia: anaesthesia ?? this.anaesthesia,
      allergies: allergies ?? this.allergies,
      contacts: contacts ?? this.contacts,
      doctorPlan: doctorPlan ?? this.doctorPlan,
      selectedFactors: selectedFactors ?? this.selectedFactors,
      origin: origin ?? this.origin,
      archiveDate: archiveDate ?? this.archiveDate,
      consentConfirmedAt: consentConfirmedAt ?? this.consentConfirmedAt,
      usualEpisode: usualEpisode ?? this.usualEpisode,
      calming: calming ?? this.calming,
      feeding: feeding ?? this.feeding,
      enabledDetails: enabledDetails ?? this.enabledDetails,
      doNotGive: doNotGive ?? this.doNotGive,
      contactList: contactList ?? this.contactList,
      doctorPlanChangedOn: doctorPlanChangedOn ?? this.doctorPlanChangedOn,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(
        $ChildrenTable.$convertercreatedAt.toSql(createdAt.value),
      );
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(
        $ChildrenTable.$converterupdatedAt.toSql(updatedAt.value),
      );
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (author.present) {
      map['author'] = Variable<String>(author.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(
        $ChildrenTable.$converterdeletedAtn.toSql(deletedAt.value),
      );
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (birthDate.present) {
      map['birth_date'] = Variable<String>(
        $ChildrenTable.$converterbirthDate.toSql(birthDate.value),
      );
    }
    if (variant.present) {
      map['variant'] = Variable<String>(variant.value);
    }
    if (avatarColor.present) {
      map['avatar_color'] = Variable<int>(avatarColor.value);
    }
    if (epilepsy.present) {
      map['epilepsy'] = Variable<String>(
        $ChildrenTable.$converterepilepsyn.toSql(epilepsy.value),
      );
    }
    if (qtcMs.present) {
      map['qtc_ms'] = Variable<int>(qtcMs.value);
    }
    if (qtcDate.present) {
      map['qtc_date'] = Variable<String>(
        $ChildrenTable.$converterqtcDaten.toSql(qtcDate.value),
      );
    }
    if (apnea.present) {
      map['apnea'] = Variable<String>(
        $ChildrenTable.$converterapnean.toSql(apnea.value),
      );
    }
    if (anaesthesia.present) {
      map['anaesthesia'] = Variable<String>(anaesthesia.value);
    }
    if (allergies.present) {
      map['allergies'] = Variable<String>(allergies.value);
    }
    if (contacts.present) {
      map['contacts'] = Variable<String>(contacts.value);
    }
    if (doctorPlan.present) {
      map['doctor_plan'] = Variable<String>(doctorPlan.value);
    }
    if (selectedFactors.present) {
      map['selected_factors'] = Variable<String>(
        $ChildrenTable.$converterselectedFactorsn.toSql(selectedFactors.value),
      );
    }
    if (origin.present) {
      map['origin'] = Variable<String>(
        $ChildrenTable.$converterorigin.toSql(origin.value),
      );
    }
    if (archiveDate.present) {
      map['archive_date'] = Variable<String>(
        $ChildrenTable.$converterarchiveDaten.toSql(archiveDate.value),
      );
    }
    if (consentConfirmedAt.present) {
      map['consent_confirmed_at'] = Variable<int>(
        $ChildrenTable.$converterconsentConfirmedAtn.toSql(
          consentConfirmedAt.value,
        ),
      );
    }
    if (usualEpisode.present) {
      map['usual_episode'] = Variable<String>(usualEpisode.value);
    }
    if (calming.present) {
      map['calming'] = Variable<String>(calming.value);
    }
    if (feeding.present) {
      map['feeding'] = Variable<String>(feeding.value);
    }
    if (enabledDetails.present) {
      map['enabled_details'] = Variable<String>(
        $ChildrenTable.$converterenabledDetails.toSql(enabledDetails.value),
      );
    }
    if (doNotGive.present) {
      map['do_not_give'] = Variable<String>(doNotGive.value);
    }
    if (contactList.present) {
      map['contact_list'] = Variable<String>(
        $ChildrenTable.$convertercontactList.toSql(contactList.value),
      );
    }
    if (doctorPlanChangedOn.present) {
      map['doctor_plan_changed_on'] = Variable<String>(
        $ChildrenTable.$converterdoctorPlanChangedOnn.toSql(
          doctorPlanChangedOn.value,
        ),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChildrenCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('revision: $revision, ')
          ..write('deviceId: $deviceId, ')
          ..write('author: $author, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('name: $name, ')
          ..write('birthDate: $birthDate, ')
          ..write('variant: $variant, ')
          ..write('avatarColor: $avatarColor, ')
          ..write('epilepsy: $epilepsy, ')
          ..write('qtcMs: $qtcMs, ')
          ..write('qtcDate: $qtcDate, ')
          ..write('apnea: $apnea, ')
          ..write('anaesthesia: $anaesthesia, ')
          ..write('allergies: $allergies, ')
          ..write('contacts: $contacts, ')
          ..write('doctorPlan: $doctorPlan, ')
          ..write('selectedFactors: $selectedFactors, ')
          ..write('origin: $origin, ')
          ..write('archiveDate: $archiveDate, ')
          ..write('consentConfirmedAt: $consentConfirmedAt, ')
          ..write('usualEpisode: $usualEpisode, ')
          ..write('calming: $calming, ')
          ..write('feeding: $feeding, ')
          ..write('enabledDetails: $enabledDetails, ')
          ..write('doNotGive: $doNotGive, ')
          ..write('contactList: $contactList, ')
          ..write('doctorPlanChangedOn: $doctorPlanChangedOn, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EpisodesTable extends Episodes with TableInfo<$EpisodesTable, Episode> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EpisodesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _childIdMeta = const VerificationMeta(
    'childId',
  );
  @override
  late final GeneratedColumn<String> childId = GeneratedColumn<String>(
    'child_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES children (id)',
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
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> createdAt =
      GeneratedColumn<int>(
        'created_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($EpisodesTable.$convertercreatedAt);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> updatedAt =
      GeneratedColumn<int>(
        'updated_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($EpisodesTable.$converterupdatedAt);
  static const VerificationMeta _revisionMeta = const VerificationMeta(
    'revision',
  );
  @override
  late final GeneratedColumn<int> revision = GeneratedColumn<int>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, int> deletedAt =
      GeneratedColumn<int>(
        'deleted_at',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($EpisodesTable.$converterdeletedAtn);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> startedAt =
      GeneratedColumn<int>(
        'started_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($EpisodesTable.$converterstartedAt);
  static const VerificationMeta _startedAtOffsetMeta = const VerificationMeta(
    'startedAtOffset',
  );
  @override
  late final GeneratedColumn<int> startedAtOffset = GeneratedColumn<int>(
    'started_at_offset',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<StartPrecision, String>
  startPrecision = GeneratedColumn<String>(
    'start_precision',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<StartPrecision>($EpisodesTable.$converterstartPrecision);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, int> endedAt =
      GeneratedColumn<int>(
        'ended_at',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($EpisodesTable.$converterendedAtn);
  static const VerificationMeta _endedAtOffsetMeta = const VerificationMeta(
    'endedAtOffset',
  );
  @override
  late final GeneratedColumn<int> endedAtOffset = GeneratedColumn<int>(
    'ended_at_offset',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<EpisodeEnding?, String> ending =
      GeneratedColumn<String>(
        'ending',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<EpisodeEnding?>($EpisodesTable.$converterendingn);
  @override
  late final GeneratedColumnWithTypeConverter<EpisodeType, String> type =
      GeneratedColumn<String>(
        'type',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<EpisodeType>($EpisodesTable.$convertertype);
  @override
  late final GeneratedColumnWithTypeConverter<Severity?, String> severity =
      GeneratedColumn<String>(
        'severity',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<Severity?>($EpisodesTable.$converterseverityn);
  static const VerificationMeta _painMeta = const VerificationMeta('pain');
  @override
  late final GeneratedColumn<bool> pain = GeneratedColumn<bool>(
    'pain',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("pain" IN (0, 1))',
    ),
  );
  static const VerificationMeta _breathingMeta = const VerificationMeta(
    'breathing',
  );
  @override
  late final GeneratedColumn<bool> breathing = GeneratedColumn<bool>(
    'breathing',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("breathing" IN (0, 1))',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<Answer?, String> seizureOpinion =
      GeneratedColumn<String>(
        'seizure_opinion',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<Answer?>($EpisodesTable.$converterseizureOpinionn);
  @override
  late final GeneratedColumnWithTypeConverter<AidEffect?, String> aidEffect =
      GeneratedColumn<String>(
        'aid_effect',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<AidEffect?>($EpisodesTable.$converteraidEffectn);
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<BeforeAnswer?, String>
  beforeAnswer = GeneratedColumn<String>(
    'before_answer',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<BeforeAnswer?>($EpisodesTable.$converterbeforeAnswern);
  @override
  late final GeneratedColumnWithTypeConverter<EndPrecision?, String>
  endPrecision = GeneratedColumn<String>(
    'end_precision',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<EndPrecision?>($EpisodesTable.$converterendPrecisionn);
  static const VerificationMeta _ownTypeMeta = const VerificationMeta(
    'ownType',
  );
  @override
  late final GeneratedColumn<String> ownType = GeneratedColumn<String>(
    'own_type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _approximateCountMeta = const VerificationMeta(
    'approximateCount',
  );
  @override
  late final GeneratedColumn<int> approximateCount = GeneratedColumn<int>(
    'approximate_count',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _continuesEpisodeIdMeta =
      const VerificationMeta('continuesEpisodeId');
  @override
  late final GeneratedColumn<String> continuesEpisodeId =
      GeneratedColumn<String>(
        'continues_episode_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES episodes (id) DEFERRABLE INITIALLY DEFERRED',
        ),
      );
  static const VerificationMeta _joinedIntoIdMeta = const VerificationMeta(
    'joinedIntoId',
  );
  @override
  late final GeneratedColumn<String> joinedIntoId = GeneratedColumn<String>(
    'joined_into_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES episodes (id) DEFERRABLE INITIALLY DEFERRED',
    ),
  );
  static const VerificationMeta _movedToIdMeta = const VerificationMeta(
    'movedToId',
  );
  @override
  late final GeneratedColumn<String> movedToId = GeneratedColumn<String>(
    'moved_to_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Place?, String> place =
      GeneratedColumn<String>(
        'place',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<Place?>($EpisodesTable.$converterplacen);
  @override
  late final GeneratedColumnWithTypeConverter<Answer?, String> doctorConfirmed =
      GeneratedColumn<String>(
        'doctor_confirmed',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<Answer?>($EpisodesTable.$converterdoctorConfirmedn);
  @override
  late final GeneratedColumnWithTypeConverter<Answer?, String> responds =
      GeneratedColumn<String>(
        'responds',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<Answer?>($EpisodesTable.$converterrespondsn);
  @override
  late final GeneratedColumnWithTypeConverter<Answer?, String> colourChange =
      GeneratedColumn<String>(
        'colour_change',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<Answer?>($EpisodesTable.$convertercolourChangen);
  @override
  late final GeneratedColumnWithTypeConverter<Answer?, String> breathingPause =
      GeneratedColumn<String>(
        'breathing_pause',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<Answer?>($EpisodesTable.$converterbreathingPausen);
  @override
  late final GeneratedColumnWithTypeConverter<Answer?, String> stridor =
      GeneratedColumn<String>(
        'stridor',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<Answer?>($EpisodesTable.$converterstridorn);
  @override
  late final GeneratedColumnWithTypeConverter<Answer?, String> swallowing =
      GeneratedColumn<String>(
        'swallowing',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<Answer?>($EpisodesTable.$converterswallowingn);
  @override
  late final GeneratedColumnWithTypeConverter<Answer?, String> backToUsual =
      GeneratedColumn<String>(
        'back_to_usual',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<Answer?>($EpisodesTable.$converterbackToUsualn);
  @override
  List<GeneratedColumn> get $columns => [
    childId,
    id,
    createdAt,
    updatedAt,
    revision,
    deviceId,
    author,
    deletedAt,
    startedAt,
    startedAtOffset,
    startPrecision,
    endedAt,
    endedAtOffset,
    ending,
    type,
    severity,
    pain,
    breathing,
    seizureOpinion,
    aidEffect,
    note,
    beforeAnswer,
    endPrecision,
    ownType,
    approximateCount,
    continuesEpisodeId,
    joinedIntoId,
    movedToId,
    place,
    doctorConfirmed,
    responds,
    colourChange,
    breathingPause,
    stridor,
    swallowing,
    backToUsual,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'episodes';
  @override
  VerificationContext validateIntegrity(
    Insertable<Episode> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('child_id')) {
      context.handle(
        _childIdMeta,
        childId.isAcceptableOrUnknown(data['child_id']!, _childIdMeta),
      );
    } else if (isInserting) {
      context.missing(_childIdMeta);
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('revision')) {
      context.handle(
        _revisionMeta,
        revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta),
      );
    } else if (isInserting) {
      context.missing(_revisionMeta);
    }
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
    }
    if (data.containsKey('author')) {
      context.handle(
        _authorMeta,
        author.isAcceptableOrUnknown(data['author']!, _authorMeta),
      );
    }
    if (data.containsKey('started_at_offset')) {
      context.handle(
        _startedAtOffsetMeta,
        startedAtOffset.isAcceptableOrUnknown(
          data['started_at_offset']!,
          _startedAtOffsetMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_startedAtOffsetMeta);
    }
    if (data.containsKey('ended_at_offset')) {
      context.handle(
        _endedAtOffsetMeta,
        endedAtOffset.isAcceptableOrUnknown(
          data['ended_at_offset']!,
          _endedAtOffsetMeta,
        ),
      );
    }
    if (data.containsKey('pain')) {
      context.handle(
        _painMeta,
        pain.isAcceptableOrUnknown(data['pain']!, _painMeta),
      );
    }
    if (data.containsKey('breathing')) {
      context.handle(
        _breathingMeta,
        breathing.isAcceptableOrUnknown(data['breathing']!, _breathingMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('own_type')) {
      context.handle(
        _ownTypeMeta,
        ownType.isAcceptableOrUnknown(data['own_type']!, _ownTypeMeta),
      );
    }
    if (data.containsKey('approximate_count')) {
      context.handle(
        _approximateCountMeta,
        approximateCount.isAcceptableOrUnknown(
          data['approximate_count']!,
          _approximateCountMeta,
        ),
      );
    }
    if (data.containsKey('continues_episode_id')) {
      context.handle(
        _continuesEpisodeIdMeta,
        continuesEpisodeId.isAcceptableOrUnknown(
          data['continues_episode_id']!,
          _continuesEpisodeIdMeta,
        ),
      );
    }
    if (data.containsKey('joined_into_id')) {
      context.handle(
        _joinedIntoIdMeta,
        joinedIntoId.isAcceptableOrUnknown(
          data['joined_into_id']!,
          _joinedIntoIdMeta,
        ),
      );
    }
    if (data.containsKey('moved_to_id')) {
      context.handle(
        _movedToIdMeta,
        movedToId.isAcceptableOrUnknown(data['moved_to_id']!, _movedToIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Episode map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Episode(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      childId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}child_id'],
      )!,
      createdAt: $EpisodesTable.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}created_at'],
        )!,
      ),
      updatedAt: $EpisodesTable.$converterupdatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}updated_at'],
        )!,
      ),
      revision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}revision'],
      )!,
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      )!,
      author: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author'],
      ),
      deletedAt: $EpisodesTable.$converterdeletedAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}deleted_at'],
        ),
      ),
      startedAt: $EpisodesTable.$converterstartedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}started_at'],
        )!,
      ),
      startedAtOffset: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}started_at_offset'],
      )!,
      startPrecision: $EpisodesTable.$converterstartPrecision.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}start_precision'],
        )!,
      ),
      endedAt: $EpisodesTable.$converterendedAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}ended_at'],
        ),
      ),
      endedAtOffset: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ended_at_offset'],
      ),
      ending: $EpisodesTable.$converterendingn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}ending'],
        ),
      ),
      type: $EpisodesTable.$convertertype.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}type'],
        )!,
      ),
      severity: $EpisodesTable.$converterseverityn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}severity'],
        ),
      ),
      pain: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}pain'],
      ),
      breathing: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}breathing'],
      ),
      seizureOpinion: $EpisodesTable.$converterseizureOpinionn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}seizure_opinion'],
        ),
      ),
      aidEffect: $EpisodesTable.$converteraidEffectn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}aid_effect'],
        ),
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      beforeAnswer: $EpisodesTable.$converterbeforeAnswern.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}before_answer'],
        ),
      ),
      endPrecision: $EpisodesTable.$converterendPrecisionn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}end_precision'],
        ),
      ),
      ownType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}own_type'],
      ),
      approximateCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}approximate_count'],
      ),
      continuesEpisodeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}continues_episode_id'],
      ),
      joinedIntoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}joined_into_id'],
      ),
      movedToId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}moved_to_id'],
      ),
      place: $EpisodesTable.$converterplacen.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}place'],
        ),
      ),
      doctorConfirmed: $EpisodesTable.$converterdoctorConfirmedn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}doctor_confirmed'],
        ),
      ),
      responds: $EpisodesTable.$converterrespondsn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}responds'],
        ),
      ),
      colourChange: $EpisodesTable.$convertercolourChangen.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}colour_change'],
        ),
      ),
      breathingPause: $EpisodesTable.$converterbreathingPausen.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}breathing_pause'],
        ),
      ),
      stridor: $EpisodesTable.$converterstridorn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}stridor'],
        ),
      ),
      swallowing: $EpisodesTable.$converterswallowingn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}swallowing'],
        ),
      ),
      backToUsual: $EpisodesTable.$converterbackToUsualn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}back_to_usual'],
        ),
      ),
    );
  }

  @override
  $EpisodesTable createAlias(String alias) {
    return $EpisodesTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $convertercreatedAt =
      const UtcConverter();
  static TypeConverter<DateTime, int> $converterupdatedAt =
      const UtcConverter();
  static TypeConverter<DateTime, int> $converterdeletedAt =
      const UtcConverter();
  static TypeConverter<DateTime?, int?> $converterdeletedAtn =
      NullAwareTypeConverter.wrap($converterdeletedAt);
  static TypeConverter<DateTime, int> $converterstartedAt =
      const UtcConverter();
  static JsonTypeConverter2<StartPrecision, String, String>
  $converterstartPrecision = const EnumNameConverter<StartPrecision>(
    StartPrecision.values,
  );
  static TypeConverter<DateTime, int> $converterendedAt = const UtcConverter();
  static TypeConverter<DateTime?, int?> $converterendedAtn =
      NullAwareTypeConverter.wrap($converterendedAt);
  static JsonTypeConverter2<EpisodeEnding, String, String> $converterending =
      const EnumNameConverter<EpisodeEnding>(EpisodeEnding.values);
  static JsonTypeConverter2<EpisodeEnding?, String?, String?>
  $converterendingn = JsonTypeConverter2.asNullable($converterending);
  static JsonTypeConverter2<EpisodeType, String, String> $convertertype =
      const EnumNameConverter<EpisodeType>(EpisodeType.values);
  static JsonTypeConverter2<Severity, String, String> $converterseverity =
      const EnumNameConverter<Severity>(Severity.values);
  static JsonTypeConverter2<Severity?, String?, String?> $converterseverityn =
      JsonTypeConverter2.asNullable($converterseverity);
  static JsonTypeConverter2<Answer, String, String> $converterseizureOpinion =
      const EnumNameConverter<Answer>(Answer.values);
  static JsonTypeConverter2<Answer?, String?, String?>
  $converterseizureOpinionn = JsonTypeConverter2.asNullable(
    $converterseizureOpinion,
  );
  static JsonTypeConverter2<AidEffect, String, String> $converteraidEffect =
      const EnumNameConverter<AidEffect>(AidEffect.values);
  static JsonTypeConverter2<AidEffect?, String?, String?> $converteraidEffectn =
      JsonTypeConverter2.asNullable($converteraidEffect);
  static JsonTypeConverter2<BeforeAnswer, String, String>
  $converterbeforeAnswer = const EnumNameConverter<BeforeAnswer>(
    BeforeAnswer.values,
  );
  static JsonTypeConverter2<BeforeAnswer?, String?, String?>
  $converterbeforeAnswern = JsonTypeConverter2.asNullable(
    $converterbeforeAnswer,
  );
  static JsonTypeConverter2<EndPrecision, String, String>
  $converterendPrecision = const EnumNameConverter<EndPrecision>(
    EndPrecision.values,
  );
  static JsonTypeConverter2<EndPrecision?, String?, String?>
  $converterendPrecisionn = JsonTypeConverter2.asNullable(
    $converterendPrecision,
  );
  static JsonTypeConverter2<Place, String, String> $converterplace =
      const EnumNameConverter<Place>(Place.values);
  static JsonTypeConverter2<Place?, String?, String?> $converterplacen =
      JsonTypeConverter2.asNullable($converterplace);
  static JsonTypeConverter2<Answer, String, String> $converterdoctorConfirmed =
      const EnumNameConverter<Answer>(Answer.values);
  static JsonTypeConverter2<Answer?, String?, String?>
  $converterdoctorConfirmedn = JsonTypeConverter2.asNullable(
    $converterdoctorConfirmed,
  );
  static JsonTypeConverter2<Answer, String, String> $converterresponds =
      const EnumNameConverter<Answer>(Answer.values);
  static JsonTypeConverter2<Answer?, String?, String?> $converterrespondsn =
      JsonTypeConverter2.asNullable($converterresponds);
  static JsonTypeConverter2<Answer, String, String> $convertercolourChange =
      const EnumNameConverter<Answer>(Answer.values);
  static JsonTypeConverter2<Answer?, String?, String?> $convertercolourChangen =
      JsonTypeConverter2.asNullable($convertercolourChange);
  static JsonTypeConverter2<Answer, String, String> $converterbreathingPause =
      const EnumNameConverter<Answer>(Answer.values);
  static JsonTypeConverter2<Answer?, String?, String?>
  $converterbreathingPausen = JsonTypeConverter2.asNullable(
    $converterbreathingPause,
  );
  static JsonTypeConverter2<Answer, String, String> $converterstridor =
      const EnumNameConverter<Answer>(Answer.values);
  static JsonTypeConverter2<Answer?, String?, String?> $converterstridorn =
      JsonTypeConverter2.asNullable($converterstridor);
  static JsonTypeConverter2<Answer, String, String> $converterswallowing =
      const EnumNameConverter<Answer>(Answer.values);
  static JsonTypeConverter2<Answer?, String?, String?> $converterswallowingn =
      JsonTypeConverter2.asNullable($converterswallowing);
  static JsonTypeConverter2<Answer, String, String> $converterbackToUsual =
      const EnumNameConverter<Answer>(Answer.values);
  static JsonTypeConverter2<Answer?, String?, String?> $converterbackToUsualn =
      JsonTypeConverter2.asNullable($converterbackToUsual);
}

class EpisodesCompanion extends UpdateCompanion<Episode> {
  final Value<String> childId;
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> revision;
  final Value<String> deviceId;
  final Value<String?> author;
  final Value<DateTime?> deletedAt;
  final Value<DateTime> startedAt;
  final Value<int> startedAtOffset;
  final Value<StartPrecision> startPrecision;
  final Value<DateTime?> endedAt;
  final Value<int?> endedAtOffset;
  final Value<EpisodeEnding?> ending;
  final Value<EpisodeType> type;
  final Value<Severity?> severity;
  final Value<bool?> pain;
  final Value<bool?> breathing;
  final Value<Answer?> seizureOpinion;
  final Value<AidEffect?> aidEffect;
  final Value<String?> note;
  final Value<BeforeAnswer?> beforeAnswer;
  final Value<EndPrecision?> endPrecision;
  final Value<String?> ownType;
  final Value<int?> approximateCount;
  final Value<String?> continuesEpisodeId;
  final Value<String?> joinedIntoId;
  final Value<String?> movedToId;
  final Value<Place?> place;
  final Value<Answer?> doctorConfirmed;
  final Value<Answer?> responds;
  final Value<Answer?> colourChange;
  final Value<Answer?> breathingPause;
  final Value<Answer?> stridor;
  final Value<Answer?> swallowing;
  final Value<Answer?> backToUsual;
  final Value<int> rowid;
  const EpisodesCompanion({
    this.childId = const Value.absent(),
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.revision = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.author = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.startedAtOffset = const Value.absent(),
    this.startPrecision = const Value.absent(),
    this.endedAt = const Value.absent(),
    this.endedAtOffset = const Value.absent(),
    this.ending = const Value.absent(),
    this.type = const Value.absent(),
    this.severity = const Value.absent(),
    this.pain = const Value.absent(),
    this.breathing = const Value.absent(),
    this.seizureOpinion = const Value.absent(),
    this.aidEffect = const Value.absent(),
    this.note = const Value.absent(),
    this.beforeAnswer = const Value.absent(),
    this.endPrecision = const Value.absent(),
    this.ownType = const Value.absent(),
    this.approximateCount = const Value.absent(),
    this.continuesEpisodeId = const Value.absent(),
    this.joinedIntoId = const Value.absent(),
    this.movedToId = const Value.absent(),
    this.place = const Value.absent(),
    this.doctorConfirmed = const Value.absent(),
    this.responds = const Value.absent(),
    this.colourChange = const Value.absent(),
    this.breathingPause = const Value.absent(),
    this.stridor = const Value.absent(),
    this.swallowing = const Value.absent(),
    this.backToUsual = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EpisodesCompanion.insert({
    required String childId,
    required String id,
    required DateTime createdAt,
    required DateTime updatedAt,
    required int revision,
    required String deviceId,
    this.author = const Value.absent(),
    this.deletedAt = const Value.absent(),
    required DateTime startedAt,
    required int startedAtOffset,
    required StartPrecision startPrecision,
    this.endedAt = const Value.absent(),
    this.endedAtOffset = const Value.absent(),
    this.ending = const Value.absent(),
    required EpisodeType type,
    this.severity = const Value.absent(),
    this.pain = const Value.absent(),
    this.breathing = const Value.absent(),
    this.seizureOpinion = const Value.absent(),
    this.aidEffect = const Value.absent(),
    this.note = const Value.absent(),
    this.beforeAnswer = const Value.absent(),
    this.endPrecision = const Value.absent(),
    this.ownType = const Value.absent(),
    this.approximateCount = const Value.absent(),
    this.continuesEpisodeId = const Value.absent(),
    this.joinedIntoId = const Value.absent(),
    this.movedToId = const Value.absent(),
    this.place = const Value.absent(),
    this.doctorConfirmed = const Value.absent(),
    this.responds = const Value.absent(),
    this.colourChange = const Value.absent(),
    this.breathingPause = const Value.absent(),
    this.stridor = const Value.absent(),
    this.swallowing = const Value.absent(),
    this.backToUsual = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : childId = Value(childId),
       id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       revision = Value(revision),
       deviceId = Value(deviceId),
       startedAt = Value(startedAt),
       startedAtOffset = Value(startedAtOffset),
       startPrecision = Value(startPrecision),
       type = Value(type);
  static Insertable<Episode> custom({
    Expression<String>? childId,
    Expression<String>? id,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? revision,
    Expression<String>? deviceId,
    Expression<String>? author,
    Expression<int>? deletedAt,
    Expression<int>? startedAt,
    Expression<int>? startedAtOffset,
    Expression<String>? startPrecision,
    Expression<int>? endedAt,
    Expression<int>? endedAtOffset,
    Expression<String>? ending,
    Expression<String>? type,
    Expression<String>? severity,
    Expression<bool>? pain,
    Expression<bool>? breathing,
    Expression<String>? seizureOpinion,
    Expression<String>? aidEffect,
    Expression<String>? note,
    Expression<String>? beforeAnswer,
    Expression<String>? endPrecision,
    Expression<String>? ownType,
    Expression<int>? approximateCount,
    Expression<String>? continuesEpisodeId,
    Expression<String>? joinedIntoId,
    Expression<String>? movedToId,
    Expression<String>? place,
    Expression<String>? doctorConfirmed,
    Expression<String>? responds,
    Expression<String>? colourChange,
    Expression<String>? breathingPause,
    Expression<String>? stridor,
    Expression<String>? swallowing,
    Expression<String>? backToUsual,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (childId != null) 'child_id': childId,
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (revision != null) 'revision': revision,
      if (deviceId != null) 'device_id': deviceId,
      if (author != null) 'author': author,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (startedAt != null) 'started_at': startedAt,
      if (startedAtOffset != null) 'started_at_offset': startedAtOffset,
      if (startPrecision != null) 'start_precision': startPrecision,
      if (endedAt != null) 'ended_at': endedAt,
      if (endedAtOffset != null) 'ended_at_offset': endedAtOffset,
      if (ending != null) 'ending': ending,
      if (type != null) 'type': type,
      if (severity != null) 'severity': severity,
      if (pain != null) 'pain': pain,
      if (breathing != null) 'breathing': breathing,
      if (seizureOpinion != null) 'seizure_opinion': seizureOpinion,
      if (aidEffect != null) 'aid_effect': aidEffect,
      if (note != null) 'note': note,
      if (beforeAnswer != null) 'before_answer': beforeAnswer,
      if (endPrecision != null) 'end_precision': endPrecision,
      if (ownType != null) 'own_type': ownType,
      if (approximateCount != null) 'approximate_count': approximateCount,
      if (continuesEpisodeId != null)
        'continues_episode_id': continuesEpisodeId,
      if (joinedIntoId != null) 'joined_into_id': joinedIntoId,
      if (movedToId != null) 'moved_to_id': movedToId,
      if (place != null) 'place': place,
      if (doctorConfirmed != null) 'doctor_confirmed': doctorConfirmed,
      if (responds != null) 'responds': responds,
      if (colourChange != null) 'colour_change': colourChange,
      if (breathingPause != null) 'breathing_pause': breathingPause,
      if (stridor != null) 'stridor': stridor,
      if (swallowing != null) 'swallowing': swallowing,
      if (backToUsual != null) 'back_to_usual': backToUsual,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EpisodesCompanion copyWith({
    Value<String>? childId,
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? revision,
    Value<String>? deviceId,
    Value<String?>? author,
    Value<DateTime?>? deletedAt,
    Value<DateTime>? startedAt,
    Value<int>? startedAtOffset,
    Value<StartPrecision>? startPrecision,
    Value<DateTime?>? endedAt,
    Value<int?>? endedAtOffset,
    Value<EpisodeEnding?>? ending,
    Value<EpisodeType>? type,
    Value<Severity?>? severity,
    Value<bool?>? pain,
    Value<bool?>? breathing,
    Value<Answer?>? seizureOpinion,
    Value<AidEffect?>? aidEffect,
    Value<String?>? note,
    Value<BeforeAnswer?>? beforeAnswer,
    Value<EndPrecision?>? endPrecision,
    Value<String?>? ownType,
    Value<int?>? approximateCount,
    Value<String?>? continuesEpisodeId,
    Value<String?>? joinedIntoId,
    Value<String?>? movedToId,
    Value<Place?>? place,
    Value<Answer?>? doctorConfirmed,
    Value<Answer?>? responds,
    Value<Answer?>? colourChange,
    Value<Answer?>? breathingPause,
    Value<Answer?>? stridor,
    Value<Answer?>? swallowing,
    Value<Answer?>? backToUsual,
    Value<int>? rowid,
  }) {
    return EpisodesCompanion(
      childId: childId ?? this.childId,
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      revision: revision ?? this.revision,
      deviceId: deviceId ?? this.deviceId,
      author: author ?? this.author,
      deletedAt: deletedAt ?? this.deletedAt,
      startedAt: startedAt ?? this.startedAt,
      startedAtOffset: startedAtOffset ?? this.startedAtOffset,
      startPrecision: startPrecision ?? this.startPrecision,
      endedAt: endedAt ?? this.endedAt,
      endedAtOffset: endedAtOffset ?? this.endedAtOffset,
      ending: ending ?? this.ending,
      type: type ?? this.type,
      severity: severity ?? this.severity,
      pain: pain ?? this.pain,
      breathing: breathing ?? this.breathing,
      seizureOpinion: seizureOpinion ?? this.seizureOpinion,
      aidEffect: aidEffect ?? this.aidEffect,
      note: note ?? this.note,
      beforeAnswer: beforeAnswer ?? this.beforeAnswer,
      endPrecision: endPrecision ?? this.endPrecision,
      ownType: ownType ?? this.ownType,
      approximateCount: approximateCount ?? this.approximateCount,
      continuesEpisodeId: continuesEpisodeId ?? this.continuesEpisodeId,
      joinedIntoId: joinedIntoId ?? this.joinedIntoId,
      movedToId: movedToId ?? this.movedToId,
      place: place ?? this.place,
      doctorConfirmed: doctorConfirmed ?? this.doctorConfirmed,
      responds: responds ?? this.responds,
      colourChange: colourChange ?? this.colourChange,
      breathingPause: breathingPause ?? this.breathingPause,
      stridor: stridor ?? this.stridor,
      swallowing: swallowing ?? this.swallowing,
      backToUsual: backToUsual ?? this.backToUsual,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (childId.present) {
      map['child_id'] = Variable<String>(childId.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(
        $EpisodesTable.$convertercreatedAt.toSql(createdAt.value),
      );
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(
        $EpisodesTable.$converterupdatedAt.toSql(updatedAt.value),
      );
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (author.present) {
      map['author'] = Variable<String>(author.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(
        $EpisodesTable.$converterdeletedAtn.toSql(deletedAt.value),
      );
    }
    if (startedAt.present) {
      map['started_at'] = Variable<int>(
        $EpisodesTable.$converterstartedAt.toSql(startedAt.value),
      );
    }
    if (startedAtOffset.present) {
      map['started_at_offset'] = Variable<int>(startedAtOffset.value);
    }
    if (startPrecision.present) {
      map['start_precision'] = Variable<String>(
        $EpisodesTable.$converterstartPrecision.toSql(startPrecision.value),
      );
    }
    if (endedAt.present) {
      map['ended_at'] = Variable<int>(
        $EpisodesTable.$converterendedAtn.toSql(endedAt.value),
      );
    }
    if (endedAtOffset.present) {
      map['ended_at_offset'] = Variable<int>(endedAtOffset.value);
    }
    if (ending.present) {
      map['ending'] = Variable<String>(
        $EpisodesTable.$converterendingn.toSql(ending.value),
      );
    }
    if (type.present) {
      map['type'] = Variable<String>(
        $EpisodesTable.$convertertype.toSql(type.value),
      );
    }
    if (severity.present) {
      map['severity'] = Variable<String>(
        $EpisodesTable.$converterseverityn.toSql(severity.value),
      );
    }
    if (pain.present) {
      map['pain'] = Variable<bool>(pain.value);
    }
    if (breathing.present) {
      map['breathing'] = Variable<bool>(breathing.value);
    }
    if (seizureOpinion.present) {
      map['seizure_opinion'] = Variable<String>(
        $EpisodesTable.$converterseizureOpinionn.toSql(seizureOpinion.value),
      );
    }
    if (aidEffect.present) {
      map['aid_effect'] = Variable<String>(
        $EpisodesTable.$converteraidEffectn.toSql(aidEffect.value),
      );
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (beforeAnswer.present) {
      map['before_answer'] = Variable<String>(
        $EpisodesTable.$converterbeforeAnswern.toSql(beforeAnswer.value),
      );
    }
    if (endPrecision.present) {
      map['end_precision'] = Variable<String>(
        $EpisodesTable.$converterendPrecisionn.toSql(endPrecision.value),
      );
    }
    if (ownType.present) {
      map['own_type'] = Variable<String>(ownType.value);
    }
    if (approximateCount.present) {
      map['approximate_count'] = Variable<int>(approximateCount.value);
    }
    if (continuesEpisodeId.present) {
      map['continues_episode_id'] = Variable<String>(continuesEpisodeId.value);
    }
    if (joinedIntoId.present) {
      map['joined_into_id'] = Variable<String>(joinedIntoId.value);
    }
    if (movedToId.present) {
      map['moved_to_id'] = Variable<String>(movedToId.value);
    }
    if (place.present) {
      map['place'] = Variable<String>(
        $EpisodesTable.$converterplacen.toSql(place.value),
      );
    }
    if (doctorConfirmed.present) {
      map['doctor_confirmed'] = Variable<String>(
        $EpisodesTable.$converterdoctorConfirmedn.toSql(doctorConfirmed.value),
      );
    }
    if (responds.present) {
      map['responds'] = Variable<String>(
        $EpisodesTable.$converterrespondsn.toSql(responds.value),
      );
    }
    if (colourChange.present) {
      map['colour_change'] = Variable<String>(
        $EpisodesTable.$convertercolourChangen.toSql(colourChange.value),
      );
    }
    if (breathingPause.present) {
      map['breathing_pause'] = Variable<String>(
        $EpisodesTable.$converterbreathingPausen.toSql(breathingPause.value),
      );
    }
    if (stridor.present) {
      map['stridor'] = Variable<String>(
        $EpisodesTable.$converterstridorn.toSql(stridor.value),
      );
    }
    if (swallowing.present) {
      map['swallowing'] = Variable<String>(
        $EpisodesTable.$converterswallowingn.toSql(swallowing.value),
      );
    }
    if (backToUsual.present) {
      map['back_to_usual'] = Variable<String>(
        $EpisodesTable.$converterbackToUsualn.toSql(backToUsual.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EpisodesCompanion(')
          ..write('childId: $childId, ')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('revision: $revision, ')
          ..write('deviceId: $deviceId, ')
          ..write('author: $author, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('startedAt: $startedAt, ')
          ..write('startedAtOffset: $startedAtOffset, ')
          ..write('startPrecision: $startPrecision, ')
          ..write('endedAt: $endedAt, ')
          ..write('endedAtOffset: $endedAtOffset, ')
          ..write('ending: $ending, ')
          ..write('type: $type, ')
          ..write('severity: $severity, ')
          ..write('pain: $pain, ')
          ..write('breathing: $breathing, ')
          ..write('seizureOpinion: $seizureOpinion, ')
          ..write('aidEffect: $aidEffect, ')
          ..write('note: $note, ')
          ..write('beforeAnswer: $beforeAnswer, ')
          ..write('endPrecision: $endPrecision, ')
          ..write('ownType: $ownType, ')
          ..write('approximateCount: $approximateCount, ')
          ..write('continuesEpisodeId: $continuesEpisodeId, ')
          ..write('joinedIntoId: $joinedIntoId, ')
          ..write('movedToId: $movedToId, ')
          ..write('place: $place, ')
          ..write('doctorConfirmed: $doctorConfirmed, ')
          ..write('responds: $responds, ')
          ..write('colourChange: $colourChange, ')
          ..write('breathingPause: $breathingPause, ')
          ..write('stridor: $stridor, ')
          ..write('swallowing: $swallowing, ')
          ..write('backToUsual: $backToUsual, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EpisodeEventsTable extends EpisodeEvents
    with TableInfo<$EpisodeEventsTable, EpisodeEvent> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EpisodeEventsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _childIdMeta = const VerificationMeta(
    'childId',
  );
  @override
  late final GeneratedColumn<String> childId = GeneratedColumn<String>(
    'child_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES children (id)',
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
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> createdAt =
      GeneratedColumn<int>(
        'created_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($EpisodeEventsTable.$convertercreatedAt);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> updatedAt =
      GeneratedColumn<int>(
        'updated_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($EpisodeEventsTable.$converterupdatedAt);
  static const VerificationMeta _revisionMeta = const VerificationMeta(
    'revision',
  );
  @override
  late final GeneratedColumn<int> revision = GeneratedColumn<int>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, int> deletedAt =
      GeneratedColumn<int>(
        'deleted_at',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($EpisodeEventsTable.$converterdeletedAtn);
  static const VerificationMeta _episodeIdMeta = const VerificationMeta(
    'episodeId',
  );
  @override
  late final GeneratedColumn<String> episodeId = GeneratedColumn<String>(
    'episode_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES episodes (id)',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> happenedAt =
      GeneratedColumn<int>(
        'happened_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($EpisodeEventsTable.$converterhappenedAt);
  static const VerificationMeta _happenedAtOffsetMeta = const VerificationMeta(
    'happenedAtOffset',
  );
  @override
  late final GeneratedColumn<int> happenedAtOffset = GeneratedColumn<int>(
    'happened_at_offset',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<EpisodeEventType, String> type =
      GeneratedColumn<String>(
        'type',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<EpisodeEventType>($EpisodeEventsTable.$convertertype);
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    childId,
    id,
    createdAt,
    updatedAt,
    revision,
    deviceId,
    author,
    deletedAt,
    episodeId,
    happenedAt,
    happenedAtOffset,
    type,
    value,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'episode_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<EpisodeEvent> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('child_id')) {
      context.handle(
        _childIdMeta,
        childId.isAcceptableOrUnknown(data['child_id']!, _childIdMeta),
      );
    } else if (isInserting) {
      context.missing(_childIdMeta);
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('revision')) {
      context.handle(
        _revisionMeta,
        revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta),
      );
    } else if (isInserting) {
      context.missing(_revisionMeta);
    }
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
    }
    if (data.containsKey('author')) {
      context.handle(
        _authorMeta,
        author.isAcceptableOrUnknown(data['author']!, _authorMeta),
      );
    }
    if (data.containsKey('episode_id')) {
      context.handle(
        _episodeIdMeta,
        episodeId.isAcceptableOrUnknown(data['episode_id']!, _episodeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_episodeIdMeta);
    }
    if (data.containsKey('happened_at_offset')) {
      context.handle(
        _happenedAtOffsetMeta,
        happenedAtOffset.isAcceptableOrUnknown(
          data['happened_at_offset']!,
          _happenedAtOffsetMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_happenedAtOffsetMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  EpisodeEvent map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EpisodeEvent(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      childId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}child_id'],
      )!,
      createdAt: $EpisodeEventsTable.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}created_at'],
        )!,
      ),
      updatedAt: $EpisodeEventsTable.$converterupdatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}updated_at'],
        )!,
      ),
      revision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}revision'],
      )!,
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      )!,
      author: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author'],
      ),
      deletedAt: $EpisodeEventsTable.$converterdeletedAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}deleted_at'],
        ),
      ),
      episodeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}episode_id'],
      )!,
      happenedAt: $EpisodeEventsTable.$converterhappenedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}happened_at'],
        )!,
      ),
      happenedAtOffset: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}happened_at_offset'],
      )!,
      type: $EpisodeEventsTable.$convertertype.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}type'],
        )!,
      ),
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      ),
    );
  }

  @override
  $EpisodeEventsTable createAlias(String alias) {
    return $EpisodeEventsTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $convertercreatedAt =
      const UtcConverter();
  static TypeConverter<DateTime, int> $converterupdatedAt =
      const UtcConverter();
  static TypeConverter<DateTime, int> $converterdeletedAt =
      const UtcConverter();
  static TypeConverter<DateTime?, int?> $converterdeletedAtn =
      NullAwareTypeConverter.wrap($converterdeletedAt);
  static TypeConverter<DateTime, int> $converterhappenedAt =
      const UtcConverter();
  static JsonTypeConverter2<EpisodeEventType, String, String> $convertertype =
      const EnumNameConverter<EpisodeEventType>(EpisodeEventType.values);
}

class EpisodeEventsCompanion extends UpdateCompanion<EpisodeEvent> {
  final Value<String> childId;
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> revision;
  final Value<String> deviceId;
  final Value<String?> author;
  final Value<DateTime?> deletedAt;
  final Value<String> episodeId;
  final Value<DateTime> happenedAt;
  final Value<int> happenedAtOffset;
  final Value<EpisodeEventType> type;
  final Value<String?> value;
  final Value<int> rowid;
  const EpisodeEventsCompanion({
    this.childId = const Value.absent(),
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.revision = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.author = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.episodeId = const Value.absent(),
    this.happenedAt = const Value.absent(),
    this.happenedAtOffset = const Value.absent(),
    this.type = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EpisodeEventsCompanion.insert({
    required String childId,
    required String id,
    required DateTime createdAt,
    required DateTime updatedAt,
    required int revision,
    required String deviceId,
    this.author = const Value.absent(),
    this.deletedAt = const Value.absent(),
    required String episodeId,
    required DateTime happenedAt,
    required int happenedAtOffset,
    required EpisodeEventType type,
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : childId = Value(childId),
       id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       revision = Value(revision),
       deviceId = Value(deviceId),
       episodeId = Value(episodeId),
       happenedAt = Value(happenedAt),
       happenedAtOffset = Value(happenedAtOffset),
       type = Value(type);
  static Insertable<EpisodeEvent> custom({
    Expression<String>? childId,
    Expression<String>? id,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? revision,
    Expression<String>? deviceId,
    Expression<String>? author,
    Expression<int>? deletedAt,
    Expression<String>? episodeId,
    Expression<int>? happenedAt,
    Expression<int>? happenedAtOffset,
    Expression<String>? type,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (childId != null) 'child_id': childId,
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (revision != null) 'revision': revision,
      if (deviceId != null) 'device_id': deviceId,
      if (author != null) 'author': author,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (episodeId != null) 'episode_id': episodeId,
      if (happenedAt != null) 'happened_at': happenedAt,
      if (happenedAtOffset != null) 'happened_at_offset': happenedAtOffset,
      if (type != null) 'type': type,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EpisodeEventsCompanion copyWith({
    Value<String>? childId,
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? revision,
    Value<String>? deviceId,
    Value<String?>? author,
    Value<DateTime?>? deletedAt,
    Value<String>? episodeId,
    Value<DateTime>? happenedAt,
    Value<int>? happenedAtOffset,
    Value<EpisodeEventType>? type,
    Value<String?>? value,
    Value<int>? rowid,
  }) {
    return EpisodeEventsCompanion(
      childId: childId ?? this.childId,
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      revision: revision ?? this.revision,
      deviceId: deviceId ?? this.deviceId,
      author: author ?? this.author,
      deletedAt: deletedAt ?? this.deletedAt,
      episodeId: episodeId ?? this.episodeId,
      happenedAt: happenedAt ?? this.happenedAt,
      happenedAtOffset: happenedAtOffset ?? this.happenedAtOffset,
      type: type ?? this.type,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (childId.present) {
      map['child_id'] = Variable<String>(childId.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(
        $EpisodeEventsTable.$convertercreatedAt.toSql(createdAt.value),
      );
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(
        $EpisodeEventsTable.$converterupdatedAt.toSql(updatedAt.value),
      );
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (author.present) {
      map['author'] = Variable<String>(author.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(
        $EpisodeEventsTable.$converterdeletedAtn.toSql(deletedAt.value),
      );
    }
    if (episodeId.present) {
      map['episode_id'] = Variable<String>(episodeId.value);
    }
    if (happenedAt.present) {
      map['happened_at'] = Variable<int>(
        $EpisodeEventsTable.$converterhappenedAt.toSql(happenedAt.value),
      );
    }
    if (happenedAtOffset.present) {
      map['happened_at_offset'] = Variable<int>(happenedAtOffset.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(
        $EpisodeEventsTable.$convertertype.toSql(type.value),
      );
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
    return (StringBuffer('EpisodeEventsCompanion(')
          ..write('childId: $childId, ')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('revision: $revision, ')
          ..write('deviceId: $deviceId, ')
          ..write('author: $author, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('episodeId: $episodeId, ')
          ..write('happenedAt: $happenedAt, ')
          ..write('happenedAtOffset: $happenedAtOffset, ')
          ..write('type: $type, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EpisodePartsTable extends EpisodeParts
    with TableInfo<$EpisodePartsTable, EpisodePart> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EpisodePartsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _childIdMeta = const VerificationMeta(
    'childId',
  );
  @override
  late final GeneratedColumn<String> childId = GeneratedColumn<String>(
    'child_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES children (id)',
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
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> createdAt =
      GeneratedColumn<int>(
        'created_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($EpisodePartsTable.$convertercreatedAt);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> updatedAt =
      GeneratedColumn<int>(
        'updated_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($EpisodePartsTable.$converterupdatedAt);
  static const VerificationMeta _revisionMeta = const VerificationMeta(
    'revision',
  );
  @override
  late final GeneratedColumn<int> revision = GeneratedColumn<int>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, int> deletedAt =
      GeneratedColumn<int>(
        'deleted_at',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($EpisodePartsTable.$converterdeletedAtn);
  static const VerificationMeta _episodeIdMeta = const VerificationMeta(
    'episodeId',
  );
  @override
  late final GeneratedColumn<String> episodeId = GeneratedColumn<String>(
    'episode_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES episodes (id)',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<BodyPart, String> part =
      GeneratedColumn<String>(
        'part',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<BodyPart>($EpisodePartsTable.$converterpart);
  @override
  List<GeneratedColumn> get $columns => [
    childId,
    id,
    createdAt,
    updatedAt,
    revision,
    deviceId,
    author,
    deletedAt,
    episodeId,
    part,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'episode_parts';
  @override
  VerificationContext validateIntegrity(
    Insertable<EpisodePart> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('child_id')) {
      context.handle(
        _childIdMeta,
        childId.isAcceptableOrUnknown(data['child_id']!, _childIdMeta),
      );
    } else if (isInserting) {
      context.missing(_childIdMeta);
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('revision')) {
      context.handle(
        _revisionMeta,
        revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta),
      );
    } else if (isInserting) {
      context.missing(_revisionMeta);
    }
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
    }
    if (data.containsKey('author')) {
      context.handle(
        _authorMeta,
        author.isAcceptableOrUnknown(data['author']!, _authorMeta),
      );
    }
    if (data.containsKey('episode_id')) {
      context.handle(
        _episodeIdMeta,
        episodeId.isAcceptableOrUnknown(data['episode_id']!, _episodeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_episodeIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  EpisodePart map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EpisodePart(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      childId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}child_id'],
      )!,
      createdAt: $EpisodePartsTable.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}created_at'],
        )!,
      ),
      updatedAt: $EpisodePartsTable.$converterupdatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}updated_at'],
        )!,
      ),
      revision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}revision'],
      )!,
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      )!,
      author: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author'],
      ),
      deletedAt: $EpisodePartsTable.$converterdeletedAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}deleted_at'],
        ),
      ),
      episodeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}episode_id'],
      )!,
      part: $EpisodePartsTable.$converterpart.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}part'],
        )!,
      ),
    );
  }

  @override
  $EpisodePartsTable createAlias(String alias) {
    return $EpisodePartsTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $convertercreatedAt =
      const UtcConverter();
  static TypeConverter<DateTime, int> $converterupdatedAt =
      const UtcConverter();
  static TypeConverter<DateTime, int> $converterdeletedAt =
      const UtcConverter();
  static TypeConverter<DateTime?, int?> $converterdeletedAtn =
      NullAwareTypeConverter.wrap($converterdeletedAt);
  static JsonTypeConverter2<BodyPart, String, String> $converterpart =
      const EnumNameConverter<BodyPart>(BodyPart.values);
}

class EpisodePartsCompanion extends UpdateCompanion<EpisodePart> {
  final Value<String> childId;
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> revision;
  final Value<String> deviceId;
  final Value<String?> author;
  final Value<DateTime?> deletedAt;
  final Value<String> episodeId;
  final Value<BodyPart> part;
  final Value<int> rowid;
  const EpisodePartsCompanion({
    this.childId = const Value.absent(),
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.revision = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.author = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.episodeId = const Value.absent(),
    this.part = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EpisodePartsCompanion.insert({
    required String childId,
    required String id,
    required DateTime createdAt,
    required DateTime updatedAt,
    required int revision,
    required String deviceId,
    this.author = const Value.absent(),
    this.deletedAt = const Value.absent(),
    required String episodeId,
    required BodyPart part,
    this.rowid = const Value.absent(),
  }) : childId = Value(childId),
       id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       revision = Value(revision),
       deviceId = Value(deviceId),
       episodeId = Value(episodeId),
       part = Value(part);
  static Insertable<EpisodePart> custom({
    Expression<String>? childId,
    Expression<String>? id,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? revision,
    Expression<String>? deviceId,
    Expression<String>? author,
    Expression<int>? deletedAt,
    Expression<String>? episodeId,
    Expression<String>? part,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (childId != null) 'child_id': childId,
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (revision != null) 'revision': revision,
      if (deviceId != null) 'device_id': deviceId,
      if (author != null) 'author': author,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (episodeId != null) 'episode_id': episodeId,
      if (part != null) 'part': part,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EpisodePartsCompanion copyWith({
    Value<String>? childId,
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? revision,
    Value<String>? deviceId,
    Value<String?>? author,
    Value<DateTime?>? deletedAt,
    Value<String>? episodeId,
    Value<BodyPart>? part,
    Value<int>? rowid,
  }) {
    return EpisodePartsCompanion(
      childId: childId ?? this.childId,
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      revision: revision ?? this.revision,
      deviceId: deviceId ?? this.deviceId,
      author: author ?? this.author,
      deletedAt: deletedAt ?? this.deletedAt,
      episodeId: episodeId ?? this.episodeId,
      part: part ?? this.part,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (childId.present) {
      map['child_id'] = Variable<String>(childId.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(
        $EpisodePartsTable.$convertercreatedAt.toSql(createdAt.value),
      );
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(
        $EpisodePartsTable.$converterupdatedAt.toSql(updatedAt.value),
      );
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (author.present) {
      map['author'] = Variable<String>(author.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(
        $EpisodePartsTable.$converterdeletedAtn.toSql(deletedAt.value),
      );
    }
    if (episodeId.present) {
      map['episode_id'] = Variable<String>(episodeId.value);
    }
    if (part.present) {
      map['part'] = Variable<String>(
        $EpisodePartsTable.$converterpart.toSql(part.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EpisodePartsCompanion(')
          ..write('childId: $childId, ')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('revision: $revision, ')
          ..write('deviceId: $deviceId, ')
          ..write('author: $author, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('episodeId: $episodeId, ')
          ..write('part: $part, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PlanItemsTable extends PlanItems
    with TableInfo<$PlanItemsTable, PlanItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlanItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _childIdMeta = const VerificationMeta(
    'childId',
  );
  @override
  late final GeneratedColumn<String> childId = GeneratedColumn<String>(
    'child_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES children (id)',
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
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> createdAt =
      GeneratedColumn<int>(
        'created_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($PlanItemsTable.$convertercreatedAt);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> updatedAt =
      GeneratedColumn<int>(
        'updated_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($PlanItemsTable.$converterupdatedAt);
  static const VerificationMeta _revisionMeta = const VerificationMeta(
    'revision',
  );
  @override
  late final GeneratedColumn<int> revision = GeneratedColumn<int>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, int> deletedAt =
      GeneratedColumn<int>(
        'deleted_at',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($PlanItemsTable.$converterdeletedAtn);
  @override
  late final GeneratedColumnWithTypeConverter<PlanRole, String> role =
      GeneratedColumn<String>(
        'role',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<PlanRole>($PlanItemsTable.$converterrole);
  @override
  late final GeneratedColumnWithTypeConverter<PlanCategory, String> category =
      GeneratedColumn<String>(
        'category',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<PlanCategory>($PlanItemsTable.$convertercategory);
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
  late final GeneratedColumn<String> amount = GeneratedColumn<String>(
    'amount',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DoseUnit?, String> unit =
      GeneratedColumn<String>(
        'unit',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<DoseUnit?>($PlanItemsTable.$converterunitn);
  static const VerificationMeta _concentrationMeta = const VerificationMeta(
    'concentration',
  );
  @override
  late final GeneratedColumn<String> concentration = GeneratedColumn<String>(
    'concentration',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<GivingRoute?, String> route =
      GeneratedColumn<String>(
        'route',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<GivingRoute?>($PlanItemsTable.$converterrouten);
  @override
  late final GeneratedColumnWithTypeConverter<List<ClockTime>, String> times =
      GeneratedColumn<String>(
        'times',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<List<ClockTime>>($PlanItemsTable.$convertertimes);
  static const VerificationMeta _whenToGiveMeta = const VerificationMeta(
    'whenToGive',
  );
  @override
  late final GeneratedColumn<String> whenToGive = GeneratedColumn<String>(
    'when_to_give',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _repeatRuleMeta = const VerificationMeta(
    'repeatRule',
  );
  @override
  late final GeneratedColumn<String> repeatRule = GeneratedColumn<String>(
    'repeat_rule',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _prescribedByMeta = const VerificationMeta(
    'prescribedBy',
  );
  @override
  late final GeneratedColumn<String> prescribedBy = GeneratedColumn<String>(
    'prescribed_by',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _brandAndBatchMeta = const VerificationMeta(
    'brandAndBatch',
  );
  @override
  late final GeneratedColumn<String> brandAndBatch = GeneratedColumn<String>(
    'brand_and_batch',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<CbdType?, String> cbdType =
      GeneratedColumn<String>(
        'cbd_type',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<CbdType?>($PlanItemsTable.$convertercbdTypen);
  @override
  late final GeneratedColumnWithTypeConverter<FoodRule?, String> food =
      GeneratedColumn<String>(
        'food',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<FoodRule?>($PlanItemsTable.$converterfoodn);
  static const VerificationMeta _flowMeta = const VerificationMeta('flow');
  @override
  late final GeneratedColumn<String> flow = GeneratedColumn<String>(
    'flow',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _minutesMeta = const VerificationMeta(
    'minutes',
  );
  @override
  late final GeneratedColumn<String> minutes = GeneratedColumn<String>(
    'minutes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<OxygenDevice?, String>
  oxygenDevice = GeneratedColumn<String>(
    'oxygen_device',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<OxygenDevice?>($PlanItemsTable.$converteroxygenDevicen);
  @override
  late final GeneratedColumnWithTypeConverter<OxygenSource?, String>
  oxygenSource = GeneratedColumn<String>(
    'oxygen_source',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<OxygenSource?>($PlanItemsTable.$converteroxygenSourcen);
  static const VerificationMeta _reminderMeta = const VerificationMeta(
    'reminder',
  );
  @override
  late final GeneratedColumn<bool> reminder = GeneratedColumn<bool>(
    'reminder',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("reminder" IN (0, 1))',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<Day?, String> startedOn =
      GeneratedColumn<String>(
        'started_on',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<Day?>($PlanItemsTable.$converterstartedOnn);
  @override
  late final GeneratedColumnWithTypeConverter<Day?, String> endedOn =
      GeneratedColumn<String>(
        'ended_on',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<Day?>($PlanItemsTable.$converterendedOnn);
  static const VerificationMeta _formMeta = const VerificationMeta('form');
  @override
  late final GeneratedColumn<String> form = GeneratedColumn<String>(
    'form',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dropsPerMlMeta = const VerificationMeta(
    'dropsPerMl',
  );
  @override
  late final GeneratedColumn<double> dropsPerMl = GeneratedColumn<double>(
    'drops_per_ml',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Day?, String> expiresOn =
      GeneratedColumn<String>(
        'expires_on',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<Day?>($PlanItemsTable.$converterexpiresOnn);
  @override
  late final GeneratedColumnWithTypeConverter<Map<ClockTime, String>?, String>
  amountsByTime =
      GeneratedColumn<String>(
        'amounts_by_time',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<Map<ClockTime, String>?>(
        $PlanItemsTable.$converteramountsByTimen,
      );
  @override
  late final GeneratedColumnWithTypeConverter<Set<int>?, String> weekdays =
      GeneratedColumn<String>(
        'weekdays',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<Set<int>?>($PlanItemsTable.$converterweekdaysn);
  static const VerificationMeta _doNotStopAbruptlyMeta = const VerificationMeta(
    'doNotStopAbruptly',
  );
  @override
  late final GeneratedColumn<bool> doNotStopAbruptly = GeneratedColumn<bool>(
    'do_not_stop_abruptly',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("do_not_stop_abruptly" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _continuesIdMeta = const VerificationMeta(
    'continuesId',
  );
  @override
  late final GeneratedColumn<String> continuesId = GeneratedColumn<String>(
    'continues_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    childId,
    id,
    createdAt,
    updatedAt,
    revision,
    deviceId,
    author,
    deletedAt,
    role,
    category,
    name,
    amount,
    unit,
    concentration,
    route,
    times,
    whenToGive,
    repeatRule,
    prescribedBy,
    brandAndBatch,
    cbdType,
    food,
    flow,
    minutes,
    oxygenDevice,
    oxygenSource,
    reminder,
    startedOn,
    endedOn,
    form,
    dropsPerMl,
    expiresOn,
    amountsByTime,
    weekdays,
    doNotStopAbruptly,
    continuesId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'plan_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlanItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('child_id')) {
      context.handle(
        _childIdMeta,
        childId.isAcceptableOrUnknown(data['child_id']!, _childIdMeta),
      );
    } else if (isInserting) {
      context.missing(_childIdMeta);
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('revision')) {
      context.handle(
        _revisionMeta,
        revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta),
      );
    } else if (isInserting) {
      context.missing(_revisionMeta);
    }
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
    }
    if (data.containsKey('author')) {
      context.handle(
        _authorMeta,
        author.isAcceptableOrUnknown(data['author']!, _authorMeta),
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
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    }
    if (data.containsKey('concentration')) {
      context.handle(
        _concentrationMeta,
        concentration.isAcceptableOrUnknown(
          data['concentration']!,
          _concentrationMeta,
        ),
      );
    }
    if (data.containsKey('when_to_give')) {
      context.handle(
        _whenToGiveMeta,
        whenToGive.isAcceptableOrUnknown(
          data['when_to_give']!,
          _whenToGiveMeta,
        ),
      );
    }
    if (data.containsKey('repeat_rule')) {
      context.handle(
        _repeatRuleMeta,
        repeatRule.isAcceptableOrUnknown(data['repeat_rule']!, _repeatRuleMeta),
      );
    }
    if (data.containsKey('prescribed_by')) {
      context.handle(
        _prescribedByMeta,
        prescribedBy.isAcceptableOrUnknown(
          data['prescribed_by']!,
          _prescribedByMeta,
        ),
      );
    }
    if (data.containsKey('brand_and_batch')) {
      context.handle(
        _brandAndBatchMeta,
        brandAndBatch.isAcceptableOrUnknown(
          data['brand_and_batch']!,
          _brandAndBatchMeta,
        ),
      );
    }
    if (data.containsKey('flow')) {
      context.handle(
        _flowMeta,
        flow.isAcceptableOrUnknown(data['flow']!, _flowMeta),
      );
    }
    if (data.containsKey('minutes')) {
      context.handle(
        _minutesMeta,
        minutes.isAcceptableOrUnknown(data['minutes']!, _minutesMeta),
      );
    }
    if (data.containsKey('reminder')) {
      context.handle(
        _reminderMeta,
        reminder.isAcceptableOrUnknown(data['reminder']!, _reminderMeta),
      );
    } else if (isInserting) {
      context.missing(_reminderMeta);
    }
    if (data.containsKey('form')) {
      context.handle(
        _formMeta,
        form.isAcceptableOrUnknown(data['form']!, _formMeta),
      );
    }
    if (data.containsKey('drops_per_ml')) {
      context.handle(
        _dropsPerMlMeta,
        dropsPerMl.isAcceptableOrUnknown(
          data['drops_per_ml']!,
          _dropsPerMlMeta,
        ),
      );
    }
    if (data.containsKey('do_not_stop_abruptly')) {
      context.handle(
        _doNotStopAbruptlyMeta,
        doNotStopAbruptly.isAcceptableOrUnknown(
          data['do_not_stop_abruptly']!,
          _doNotStopAbruptlyMeta,
        ),
      );
    }
    if (data.containsKey('continues_id')) {
      context.handle(
        _continuesIdMeta,
        continuesId.isAcceptableOrUnknown(
          data['continues_id']!,
          _continuesIdMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PlanItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlanItem(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      childId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}child_id'],
      )!,
      createdAt: $PlanItemsTable.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}created_at'],
        )!,
      ),
      updatedAt: $PlanItemsTable.$converterupdatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}updated_at'],
        )!,
      ),
      revision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}revision'],
      )!,
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      )!,
      author: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author'],
      ),
      deletedAt: $PlanItemsTable.$converterdeletedAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}deleted_at'],
        ),
      ),
      role: $PlanItemsTable.$converterrole.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}role'],
        )!,
      ),
      category: $PlanItemsTable.$convertercategory.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}category'],
        )!,
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}amount'],
      ),
      unit: $PlanItemsTable.$converterunitn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}unit'],
        ),
      ),
      concentration: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}concentration'],
      ),
      route: $PlanItemsTable.$converterrouten.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}route'],
        ),
      ),
      times: $PlanItemsTable.$convertertimes.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}times'],
        )!,
      ),
      whenToGive: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}when_to_give'],
      ),
      repeatRule: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}repeat_rule'],
      ),
      prescribedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}prescribed_by'],
      ),
      brandAndBatch: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}brand_and_batch'],
      ),
      cbdType: $PlanItemsTable.$convertercbdTypen.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}cbd_type'],
        ),
      ),
      food: $PlanItemsTable.$converterfoodn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}food'],
        ),
      ),
      flow: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}flow'],
      ),
      minutes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}minutes'],
      ),
      oxygenDevice: $PlanItemsTable.$converteroxygenDevicen.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}oxygen_device'],
        ),
      ),
      oxygenSource: $PlanItemsTable.$converteroxygenSourcen.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}oxygen_source'],
        ),
      ),
      reminder: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}reminder'],
      )!,
      startedOn: $PlanItemsTable.$converterstartedOnn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}started_on'],
        ),
      ),
      endedOn: $PlanItemsTable.$converterendedOnn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}ended_on'],
        ),
      ),
      form: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}form'],
      ),
      dropsPerMl: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}drops_per_ml'],
      ),
      expiresOn: $PlanItemsTable.$converterexpiresOnn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}expires_on'],
        ),
      ),
      amountsByTime: $PlanItemsTable.$converteramountsByTimen.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}amounts_by_time'],
        ),
      ),
      weekdays: $PlanItemsTable.$converterweekdaysn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}weekdays'],
        ),
      ),
      doNotStopAbruptly: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}do_not_stop_abruptly'],
      )!,
      continuesId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}continues_id'],
      ),
    );
  }

  @override
  $PlanItemsTable createAlias(String alias) {
    return $PlanItemsTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $convertercreatedAt =
      const UtcConverter();
  static TypeConverter<DateTime, int> $converterupdatedAt =
      const UtcConverter();
  static TypeConverter<DateTime, int> $converterdeletedAt =
      const UtcConverter();
  static TypeConverter<DateTime?, int?> $converterdeletedAtn =
      NullAwareTypeConverter.wrap($converterdeletedAt);
  static JsonTypeConverter2<PlanRole, String, String> $converterrole =
      const EnumNameConverter<PlanRole>(PlanRole.values);
  static JsonTypeConverter2<PlanCategory, String, String> $convertercategory =
      const EnumNameConverter<PlanCategory>(PlanCategory.values);
  static JsonTypeConverter2<DoseUnit, String, String> $converterunit =
      const EnumNameConverter<DoseUnit>(DoseUnit.values);
  static JsonTypeConverter2<DoseUnit?, String?, String?> $converterunitn =
      JsonTypeConverter2.asNullable($converterunit);
  static JsonTypeConverter2<GivingRoute, String, String> $converterroute =
      const EnumNameConverter<GivingRoute>(GivingRoute.values);
  static JsonTypeConverter2<GivingRoute?, String?, String?> $converterrouten =
      JsonTypeConverter2.asNullable($converterroute);
  static TypeConverter<List<ClockTime>, String> $convertertimes =
      const ClockTimesConverter();
  static JsonTypeConverter2<CbdType, String, String> $convertercbdType =
      const EnumNameConverter<CbdType>(CbdType.values);
  static JsonTypeConverter2<CbdType?, String?, String?> $convertercbdTypen =
      JsonTypeConverter2.asNullable($convertercbdType);
  static JsonTypeConverter2<FoodRule, String, String> $converterfood =
      const EnumNameConverter<FoodRule>(FoodRule.values);
  static JsonTypeConverter2<FoodRule?, String?, String?> $converterfoodn =
      JsonTypeConverter2.asNullable($converterfood);
  static JsonTypeConverter2<OxygenDevice, String, String>
  $converteroxygenDevice = const EnumNameConverter<OxygenDevice>(
    OxygenDevice.values,
  );
  static JsonTypeConverter2<OxygenDevice?, String?, String?>
  $converteroxygenDevicen = JsonTypeConverter2.asNullable(
    $converteroxygenDevice,
  );
  static JsonTypeConverter2<OxygenSource, String, String>
  $converteroxygenSource = const EnumNameConverter<OxygenSource>(
    OxygenSource.values,
  );
  static JsonTypeConverter2<OxygenSource?, String?, String?>
  $converteroxygenSourcen = JsonTypeConverter2.asNullable(
    $converteroxygenSource,
  );
  static TypeConverter<Day, String> $converterstartedOn = const DayConverter();
  static TypeConverter<Day?, String?> $converterstartedOnn =
      NullAwareTypeConverter.wrap($converterstartedOn);
  static TypeConverter<Day, String> $converterendedOn = const DayConverter();
  static TypeConverter<Day?, String?> $converterendedOnn =
      NullAwareTypeConverter.wrap($converterendedOn);
  static TypeConverter<Day, String> $converterexpiresOn = const DayConverter();
  static TypeConverter<Day?, String?> $converterexpiresOnn =
      NullAwareTypeConverter.wrap($converterexpiresOn);
  static TypeConverter<Map<ClockTime, String>, String> $converteramountsByTime =
      const AmountsByTimeConverter();
  static TypeConverter<Map<ClockTime, String>?, String?>
  $converteramountsByTimen = NullAwareTypeConverter.wrap(
    $converteramountsByTime,
  );
  static TypeConverter<Set<int>, String> $converterweekdays =
      const WeekdaysConverter();
  static TypeConverter<Set<int>?, String?> $converterweekdaysn =
      NullAwareTypeConverter.wrap($converterweekdays);
}

class PlanItemsCompanion extends UpdateCompanion<PlanItem> {
  final Value<String> childId;
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> revision;
  final Value<String> deviceId;
  final Value<String?> author;
  final Value<DateTime?> deletedAt;
  final Value<PlanRole> role;
  final Value<PlanCategory> category;
  final Value<String> name;
  final Value<String?> amount;
  final Value<DoseUnit?> unit;
  final Value<String?> concentration;
  final Value<GivingRoute?> route;
  final Value<List<ClockTime>> times;
  final Value<String?> whenToGive;
  final Value<String?> repeatRule;
  final Value<String?> prescribedBy;
  final Value<String?> brandAndBatch;
  final Value<CbdType?> cbdType;
  final Value<FoodRule?> food;
  final Value<String?> flow;
  final Value<String?> minutes;
  final Value<OxygenDevice?> oxygenDevice;
  final Value<OxygenSource?> oxygenSource;
  final Value<bool> reminder;
  final Value<Day?> startedOn;
  final Value<Day?> endedOn;
  final Value<String?> form;
  final Value<double?> dropsPerMl;
  final Value<Day?> expiresOn;
  final Value<Map<ClockTime, String>?> amountsByTime;
  final Value<Set<int>?> weekdays;
  final Value<bool> doNotStopAbruptly;
  final Value<String?> continuesId;
  final Value<int> rowid;
  const PlanItemsCompanion({
    this.childId = const Value.absent(),
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.revision = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.author = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.role = const Value.absent(),
    this.category = const Value.absent(),
    this.name = const Value.absent(),
    this.amount = const Value.absent(),
    this.unit = const Value.absent(),
    this.concentration = const Value.absent(),
    this.route = const Value.absent(),
    this.times = const Value.absent(),
    this.whenToGive = const Value.absent(),
    this.repeatRule = const Value.absent(),
    this.prescribedBy = const Value.absent(),
    this.brandAndBatch = const Value.absent(),
    this.cbdType = const Value.absent(),
    this.food = const Value.absent(),
    this.flow = const Value.absent(),
    this.minutes = const Value.absent(),
    this.oxygenDevice = const Value.absent(),
    this.oxygenSource = const Value.absent(),
    this.reminder = const Value.absent(),
    this.startedOn = const Value.absent(),
    this.endedOn = const Value.absent(),
    this.form = const Value.absent(),
    this.dropsPerMl = const Value.absent(),
    this.expiresOn = const Value.absent(),
    this.amountsByTime = const Value.absent(),
    this.weekdays = const Value.absent(),
    this.doNotStopAbruptly = const Value.absent(),
    this.continuesId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PlanItemsCompanion.insert({
    required String childId,
    required String id,
    required DateTime createdAt,
    required DateTime updatedAt,
    required int revision,
    required String deviceId,
    this.author = const Value.absent(),
    this.deletedAt = const Value.absent(),
    required PlanRole role,
    required PlanCategory category,
    required String name,
    this.amount = const Value.absent(),
    this.unit = const Value.absent(),
    this.concentration = const Value.absent(),
    this.route = const Value.absent(),
    required List<ClockTime> times,
    this.whenToGive = const Value.absent(),
    this.repeatRule = const Value.absent(),
    this.prescribedBy = const Value.absent(),
    this.brandAndBatch = const Value.absent(),
    this.cbdType = const Value.absent(),
    this.food = const Value.absent(),
    this.flow = const Value.absent(),
    this.minutes = const Value.absent(),
    this.oxygenDevice = const Value.absent(),
    this.oxygenSource = const Value.absent(),
    required bool reminder,
    this.startedOn = const Value.absent(),
    this.endedOn = const Value.absent(),
    this.form = const Value.absent(),
    this.dropsPerMl = const Value.absent(),
    this.expiresOn = const Value.absent(),
    this.amountsByTime = const Value.absent(),
    this.weekdays = const Value.absent(),
    this.doNotStopAbruptly = const Value.absent(),
    this.continuesId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : childId = Value(childId),
       id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       revision = Value(revision),
       deviceId = Value(deviceId),
       role = Value(role),
       category = Value(category),
       name = Value(name),
       times = Value(times),
       reminder = Value(reminder);
  static Insertable<PlanItem> custom({
    Expression<String>? childId,
    Expression<String>? id,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? revision,
    Expression<String>? deviceId,
    Expression<String>? author,
    Expression<int>? deletedAt,
    Expression<String>? role,
    Expression<String>? category,
    Expression<String>? name,
    Expression<String>? amount,
    Expression<String>? unit,
    Expression<String>? concentration,
    Expression<String>? route,
    Expression<String>? times,
    Expression<String>? whenToGive,
    Expression<String>? repeatRule,
    Expression<String>? prescribedBy,
    Expression<String>? brandAndBatch,
    Expression<String>? cbdType,
    Expression<String>? food,
    Expression<String>? flow,
    Expression<String>? minutes,
    Expression<String>? oxygenDevice,
    Expression<String>? oxygenSource,
    Expression<bool>? reminder,
    Expression<String>? startedOn,
    Expression<String>? endedOn,
    Expression<String>? form,
    Expression<double>? dropsPerMl,
    Expression<String>? expiresOn,
    Expression<String>? amountsByTime,
    Expression<String>? weekdays,
    Expression<bool>? doNotStopAbruptly,
    Expression<String>? continuesId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (childId != null) 'child_id': childId,
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (revision != null) 'revision': revision,
      if (deviceId != null) 'device_id': deviceId,
      if (author != null) 'author': author,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (role != null) 'role': role,
      if (category != null) 'category': category,
      if (name != null) 'name': name,
      if (amount != null) 'amount': amount,
      if (unit != null) 'unit': unit,
      if (concentration != null) 'concentration': concentration,
      if (route != null) 'route': route,
      if (times != null) 'times': times,
      if (whenToGive != null) 'when_to_give': whenToGive,
      if (repeatRule != null) 'repeat_rule': repeatRule,
      if (prescribedBy != null) 'prescribed_by': prescribedBy,
      if (brandAndBatch != null) 'brand_and_batch': brandAndBatch,
      if (cbdType != null) 'cbd_type': cbdType,
      if (food != null) 'food': food,
      if (flow != null) 'flow': flow,
      if (minutes != null) 'minutes': minutes,
      if (oxygenDevice != null) 'oxygen_device': oxygenDevice,
      if (oxygenSource != null) 'oxygen_source': oxygenSource,
      if (reminder != null) 'reminder': reminder,
      if (startedOn != null) 'started_on': startedOn,
      if (endedOn != null) 'ended_on': endedOn,
      if (form != null) 'form': form,
      if (dropsPerMl != null) 'drops_per_ml': dropsPerMl,
      if (expiresOn != null) 'expires_on': expiresOn,
      if (amountsByTime != null) 'amounts_by_time': amountsByTime,
      if (weekdays != null) 'weekdays': weekdays,
      if (doNotStopAbruptly != null) 'do_not_stop_abruptly': doNotStopAbruptly,
      if (continuesId != null) 'continues_id': continuesId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PlanItemsCompanion copyWith({
    Value<String>? childId,
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? revision,
    Value<String>? deviceId,
    Value<String?>? author,
    Value<DateTime?>? deletedAt,
    Value<PlanRole>? role,
    Value<PlanCategory>? category,
    Value<String>? name,
    Value<String?>? amount,
    Value<DoseUnit?>? unit,
    Value<String?>? concentration,
    Value<GivingRoute?>? route,
    Value<List<ClockTime>>? times,
    Value<String?>? whenToGive,
    Value<String?>? repeatRule,
    Value<String?>? prescribedBy,
    Value<String?>? brandAndBatch,
    Value<CbdType?>? cbdType,
    Value<FoodRule?>? food,
    Value<String?>? flow,
    Value<String?>? minutes,
    Value<OxygenDevice?>? oxygenDevice,
    Value<OxygenSource?>? oxygenSource,
    Value<bool>? reminder,
    Value<Day?>? startedOn,
    Value<Day?>? endedOn,
    Value<String?>? form,
    Value<double?>? dropsPerMl,
    Value<Day?>? expiresOn,
    Value<Map<ClockTime, String>?>? amountsByTime,
    Value<Set<int>?>? weekdays,
    Value<bool>? doNotStopAbruptly,
    Value<String?>? continuesId,
    Value<int>? rowid,
  }) {
    return PlanItemsCompanion(
      childId: childId ?? this.childId,
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      revision: revision ?? this.revision,
      deviceId: deviceId ?? this.deviceId,
      author: author ?? this.author,
      deletedAt: deletedAt ?? this.deletedAt,
      role: role ?? this.role,
      category: category ?? this.category,
      name: name ?? this.name,
      amount: amount ?? this.amount,
      unit: unit ?? this.unit,
      concentration: concentration ?? this.concentration,
      route: route ?? this.route,
      times: times ?? this.times,
      whenToGive: whenToGive ?? this.whenToGive,
      repeatRule: repeatRule ?? this.repeatRule,
      prescribedBy: prescribedBy ?? this.prescribedBy,
      brandAndBatch: brandAndBatch ?? this.brandAndBatch,
      cbdType: cbdType ?? this.cbdType,
      food: food ?? this.food,
      flow: flow ?? this.flow,
      minutes: minutes ?? this.minutes,
      oxygenDevice: oxygenDevice ?? this.oxygenDevice,
      oxygenSource: oxygenSource ?? this.oxygenSource,
      reminder: reminder ?? this.reminder,
      startedOn: startedOn ?? this.startedOn,
      endedOn: endedOn ?? this.endedOn,
      form: form ?? this.form,
      dropsPerMl: dropsPerMl ?? this.dropsPerMl,
      expiresOn: expiresOn ?? this.expiresOn,
      amountsByTime: amountsByTime ?? this.amountsByTime,
      weekdays: weekdays ?? this.weekdays,
      doNotStopAbruptly: doNotStopAbruptly ?? this.doNotStopAbruptly,
      continuesId: continuesId ?? this.continuesId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (childId.present) {
      map['child_id'] = Variable<String>(childId.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(
        $PlanItemsTable.$convertercreatedAt.toSql(createdAt.value),
      );
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(
        $PlanItemsTable.$converterupdatedAt.toSql(updatedAt.value),
      );
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (author.present) {
      map['author'] = Variable<String>(author.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(
        $PlanItemsTable.$converterdeletedAtn.toSql(deletedAt.value),
      );
    }
    if (role.present) {
      map['role'] = Variable<String>(
        $PlanItemsTable.$converterrole.toSql(role.value),
      );
    }
    if (category.present) {
      map['category'] = Variable<String>(
        $PlanItemsTable.$convertercategory.toSql(category.value),
      );
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (amount.present) {
      map['amount'] = Variable<String>(amount.value);
    }
    if (unit.present) {
      map['unit'] = Variable<String>(
        $PlanItemsTable.$converterunitn.toSql(unit.value),
      );
    }
    if (concentration.present) {
      map['concentration'] = Variable<String>(concentration.value);
    }
    if (route.present) {
      map['route'] = Variable<String>(
        $PlanItemsTable.$converterrouten.toSql(route.value),
      );
    }
    if (times.present) {
      map['times'] = Variable<String>(
        $PlanItemsTable.$convertertimes.toSql(times.value),
      );
    }
    if (whenToGive.present) {
      map['when_to_give'] = Variable<String>(whenToGive.value);
    }
    if (repeatRule.present) {
      map['repeat_rule'] = Variable<String>(repeatRule.value);
    }
    if (prescribedBy.present) {
      map['prescribed_by'] = Variable<String>(prescribedBy.value);
    }
    if (brandAndBatch.present) {
      map['brand_and_batch'] = Variable<String>(brandAndBatch.value);
    }
    if (cbdType.present) {
      map['cbd_type'] = Variable<String>(
        $PlanItemsTable.$convertercbdTypen.toSql(cbdType.value),
      );
    }
    if (food.present) {
      map['food'] = Variable<String>(
        $PlanItemsTable.$converterfoodn.toSql(food.value),
      );
    }
    if (flow.present) {
      map['flow'] = Variable<String>(flow.value);
    }
    if (minutes.present) {
      map['minutes'] = Variable<String>(minutes.value);
    }
    if (oxygenDevice.present) {
      map['oxygen_device'] = Variable<String>(
        $PlanItemsTable.$converteroxygenDevicen.toSql(oxygenDevice.value),
      );
    }
    if (oxygenSource.present) {
      map['oxygen_source'] = Variable<String>(
        $PlanItemsTable.$converteroxygenSourcen.toSql(oxygenSource.value),
      );
    }
    if (reminder.present) {
      map['reminder'] = Variable<bool>(reminder.value);
    }
    if (startedOn.present) {
      map['started_on'] = Variable<String>(
        $PlanItemsTable.$converterstartedOnn.toSql(startedOn.value),
      );
    }
    if (endedOn.present) {
      map['ended_on'] = Variable<String>(
        $PlanItemsTable.$converterendedOnn.toSql(endedOn.value),
      );
    }
    if (form.present) {
      map['form'] = Variable<String>(form.value);
    }
    if (dropsPerMl.present) {
      map['drops_per_ml'] = Variable<double>(dropsPerMl.value);
    }
    if (expiresOn.present) {
      map['expires_on'] = Variable<String>(
        $PlanItemsTable.$converterexpiresOnn.toSql(expiresOn.value),
      );
    }
    if (amountsByTime.present) {
      map['amounts_by_time'] = Variable<String>(
        $PlanItemsTable.$converteramountsByTimen.toSql(amountsByTime.value),
      );
    }
    if (weekdays.present) {
      map['weekdays'] = Variable<String>(
        $PlanItemsTable.$converterweekdaysn.toSql(weekdays.value),
      );
    }
    if (doNotStopAbruptly.present) {
      map['do_not_stop_abruptly'] = Variable<bool>(doNotStopAbruptly.value);
    }
    if (continuesId.present) {
      map['continues_id'] = Variable<String>(continuesId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlanItemsCompanion(')
          ..write('childId: $childId, ')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('revision: $revision, ')
          ..write('deviceId: $deviceId, ')
          ..write('author: $author, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('role: $role, ')
          ..write('category: $category, ')
          ..write('name: $name, ')
          ..write('amount: $amount, ')
          ..write('unit: $unit, ')
          ..write('concentration: $concentration, ')
          ..write('route: $route, ')
          ..write('times: $times, ')
          ..write('whenToGive: $whenToGive, ')
          ..write('repeatRule: $repeatRule, ')
          ..write('prescribedBy: $prescribedBy, ')
          ..write('brandAndBatch: $brandAndBatch, ')
          ..write('cbdType: $cbdType, ')
          ..write('food: $food, ')
          ..write('flow: $flow, ')
          ..write('minutes: $minutes, ')
          ..write('oxygenDevice: $oxygenDevice, ')
          ..write('oxygenSource: $oxygenSource, ')
          ..write('reminder: $reminder, ')
          ..write('startedOn: $startedOn, ')
          ..write('endedOn: $endedOn, ')
          ..write('form: $form, ')
          ..write('dropsPerMl: $dropsPerMl, ')
          ..write('expiresOn: $expiresOn, ')
          ..write('amountsByTime: $amountsByTime, ')
          ..write('weekdays: $weekdays, ')
          ..write('doNotStopAbruptly: $doNotStopAbruptly, ')
          ..write('continuesId: $continuesId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AidGivenTableTable extends AidGivenTable
    with TableInfo<$AidGivenTableTable, AidGiven> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AidGivenTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _childIdMeta = const VerificationMeta(
    'childId',
  );
  @override
  late final GeneratedColumn<String> childId = GeneratedColumn<String>(
    'child_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES children (id)',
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
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> createdAt =
      GeneratedColumn<int>(
        'created_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($AidGivenTableTable.$convertercreatedAt);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> updatedAt =
      GeneratedColumn<int>(
        'updated_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($AidGivenTableTable.$converterupdatedAt);
  static const VerificationMeta _revisionMeta = const VerificationMeta(
    'revision',
  );
  @override
  late final GeneratedColumn<int> revision = GeneratedColumn<int>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, int> deletedAt =
      GeneratedColumn<int>(
        'deleted_at',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($AidGivenTableTable.$converterdeletedAtn);
  static const VerificationMeta _doseAmountMeta = const VerificationMeta(
    'doseAmount',
  );
  @override
  late final GeneratedColumn<String> doseAmount = GeneratedColumn<String>(
    'dose_amount',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DoseUnit?, String> doseUnit =
      GeneratedColumn<String>(
        'dose_unit',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<DoseUnit?>($AidGivenTableTable.$converterdoseUnitn);
  static const VerificationMeta _doseConcentrationMeta = const VerificationMeta(
    'doseConcentration',
  );
  @override
  late final GeneratedColumn<String> doseConcentration =
      GeneratedColumn<String>(
        'dose_concentration',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _doseFlowMeta = const VerificationMeta(
    'doseFlow',
  );
  @override
  late final GeneratedColumn<String> doseFlow = GeneratedColumn<String>(
    'dose_flow',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _doseMinutesMeta = const VerificationMeta(
    'doseMinutes',
  );
  @override
  late final GeneratedColumn<String> doseMinutes = GeneratedColumn<String>(
    'dose_minutes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _doseDropsPerMlMeta = const VerificationMeta(
    'doseDropsPerMl',
  );
  @override
  late final GeneratedColumn<double> doseDropsPerMl = GeneratedColumn<double>(
    'dose_drops_per_ml',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _episodeIdMeta = const VerificationMeta(
    'episodeId',
  );
  @override
  late final GeneratedColumn<String> episodeId = GeneratedColumn<String>(
    'episode_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES episodes (id)',
    ),
  );
  static const VerificationMeta _planItemIdMeta = const VerificationMeta(
    'planItemId',
  );
  @override
  late final GeneratedColumn<String> planItemId = GeneratedColumn<String>(
    'plan_item_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES plan_items (id)',
    ),
  );
  static const VerificationMeta _freeTextMeta = const VerificationMeta(
    'freeText',
  );
  @override
  late final GeneratedColumn<String> freeText = GeneratedColumn<String>(
    'free_text',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _actualAmountMeta = const VerificationMeta(
    'actualAmount',
  );
  @override
  late final GeneratedColumn<String> actualAmount = GeneratedColumn<String>(
    'actual_amount',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> givenAt =
      GeneratedColumn<int>(
        'given_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($AidGivenTableTable.$convertergivenAt);
  static const VerificationMeta _givenAtOffsetMeta = const VerificationMeta(
    'givenAtOffset',
  );
  @override
  late final GeneratedColumn<int> givenAtOffset = GeneratedColumn<int>(
    'given_at_offset',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, int> endedAt =
      GeneratedColumn<int>(
        'ended_at',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($AidGivenTableTable.$converterendedAtn);
  static const VerificationMeta _endedAtOffsetMeta = const VerificationMeta(
    'endedAtOffset',
  );
  @override
  late final GeneratedColumn<int> endedAtOffset = GeneratedColumn<int>(
    'ended_at_offset',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Tolerance?, String> tolerance =
      GeneratedColumn<String>(
        'tolerance',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<Tolerance?>($AidGivenTableTable.$convertertolerancen);
  static const VerificationMeta _stopReasonMeta = const VerificationMeta(
    'stopReason',
  );
  @override
  late final GeneratedColumn<String> stopReason = GeneratedColumn<String>(
    'stop_reason',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _afterEffectsMeta = const VerificationMeta(
    'afterEffects',
  );
  @override
  late final GeneratedColumn<String> afterEffects = GeneratedColumn<String>(
    'after_effects',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _productNameMeta = const VerificationMeta(
    'productName',
  );
  @override
  late final GeneratedColumn<String> productName = GeneratedColumn<String>(
    'product_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<PlanCategory?, String>
  productCategory =
      GeneratedColumn<String>(
        'product_category',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<PlanCategory?>(
        $AidGivenTableTable.$converterproductCategoryn,
      );
  @override
  List<GeneratedColumn> get $columns => [
    childId,
    id,
    createdAt,
    updatedAt,
    revision,
    deviceId,
    author,
    deletedAt,
    doseAmount,
    doseUnit,
    doseConcentration,
    doseFlow,
    doseMinutes,
    doseDropsPerMl,
    episodeId,
    planItemId,
    freeText,
    actualAmount,
    givenAt,
    givenAtOffset,
    endedAt,
    endedAtOffset,
    tolerance,
    stopReason,
    afterEffects,
    productName,
    productCategory,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'aid_given';
  @override
  VerificationContext validateIntegrity(
    Insertable<AidGiven> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('child_id')) {
      context.handle(
        _childIdMeta,
        childId.isAcceptableOrUnknown(data['child_id']!, _childIdMeta),
      );
    } else if (isInserting) {
      context.missing(_childIdMeta);
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('revision')) {
      context.handle(
        _revisionMeta,
        revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta),
      );
    } else if (isInserting) {
      context.missing(_revisionMeta);
    }
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
    }
    if (data.containsKey('author')) {
      context.handle(
        _authorMeta,
        author.isAcceptableOrUnknown(data['author']!, _authorMeta),
      );
    }
    if (data.containsKey('dose_amount')) {
      context.handle(
        _doseAmountMeta,
        doseAmount.isAcceptableOrUnknown(data['dose_amount']!, _doseAmountMeta),
      );
    }
    if (data.containsKey('dose_concentration')) {
      context.handle(
        _doseConcentrationMeta,
        doseConcentration.isAcceptableOrUnknown(
          data['dose_concentration']!,
          _doseConcentrationMeta,
        ),
      );
    }
    if (data.containsKey('dose_flow')) {
      context.handle(
        _doseFlowMeta,
        doseFlow.isAcceptableOrUnknown(data['dose_flow']!, _doseFlowMeta),
      );
    }
    if (data.containsKey('dose_minutes')) {
      context.handle(
        _doseMinutesMeta,
        doseMinutes.isAcceptableOrUnknown(
          data['dose_minutes']!,
          _doseMinutesMeta,
        ),
      );
    }
    if (data.containsKey('dose_drops_per_ml')) {
      context.handle(
        _doseDropsPerMlMeta,
        doseDropsPerMl.isAcceptableOrUnknown(
          data['dose_drops_per_ml']!,
          _doseDropsPerMlMeta,
        ),
      );
    }
    if (data.containsKey('episode_id')) {
      context.handle(
        _episodeIdMeta,
        episodeId.isAcceptableOrUnknown(data['episode_id']!, _episodeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_episodeIdMeta);
    }
    if (data.containsKey('plan_item_id')) {
      context.handle(
        _planItemIdMeta,
        planItemId.isAcceptableOrUnknown(
          data['plan_item_id']!,
          _planItemIdMeta,
        ),
      );
    }
    if (data.containsKey('free_text')) {
      context.handle(
        _freeTextMeta,
        freeText.isAcceptableOrUnknown(data['free_text']!, _freeTextMeta),
      );
    }
    if (data.containsKey('actual_amount')) {
      context.handle(
        _actualAmountMeta,
        actualAmount.isAcceptableOrUnknown(
          data['actual_amount']!,
          _actualAmountMeta,
        ),
      );
    }
    if (data.containsKey('given_at_offset')) {
      context.handle(
        _givenAtOffsetMeta,
        givenAtOffset.isAcceptableOrUnknown(
          data['given_at_offset']!,
          _givenAtOffsetMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_givenAtOffsetMeta);
    }
    if (data.containsKey('ended_at_offset')) {
      context.handle(
        _endedAtOffsetMeta,
        endedAtOffset.isAcceptableOrUnknown(
          data['ended_at_offset']!,
          _endedAtOffsetMeta,
        ),
      );
    }
    if (data.containsKey('stop_reason')) {
      context.handle(
        _stopReasonMeta,
        stopReason.isAcceptableOrUnknown(data['stop_reason']!, _stopReasonMeta),
      );
    }
    if (data.containsKey('after_effects')) {
      context.handle(
        _afterEffectsMeta,
        afterEffects.isAcceptableOrUnknown(
          data['after_effects']!,
          _afterEffectsMeta,
        ),
      );
    }
    if (data.containsKey('product_name')) {
      context.handle(
        _productNameMeta,
        productName.isAcceptableOrUnknown(
          data['product_name']!,
          _productNameMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AidGiven map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AidGiven(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      childId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}child_id'],
      )!,
      createdAt: $AidGivenTableTable.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}created_at'],
        )!,
      ),
      updatedAt: $AidGivenTableTable.$converterupdatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}updated_at'],
        )!,
      ),
      revision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}revision'],
      )!,
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      )!,
      author: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author'],
      ),
      deletedAt: $AidGivenTableTable.$converterdeletedAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}deleted_at'],
        ),
      ),
      episodeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}episode_id'],
      )!,
      planItemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}plan_item_id'],
      ),
      freeText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}free_text'],
      ),
      actualAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}actual_amount'],
      ),
      givenAt: $AidGivenTableTable.$convertergivenAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}given_at'],
        )!,
      ),
      givenAtOffset: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}given_at_offset'],
      )!,
      endedAt: $AidGivenTableTable.$converterendedAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}ended_at'],
        ),
      ),
      endedAtOffset: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ended_at_offset'],
      ),
      tolerance: $AidGivenTableTable.$convertertolerancen.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}tolerance'],
        ),
      ),
      stopReason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}stop_reason'],
      ),
      afterEffects: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}after_effects'],
      ),
      doseAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dose_amount'],
      ),
      doseUnit: $AidGivenTableTable.$converterdoseUnitn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}dose_unit'],
        ),
      ),
      doseConcentration: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dose_concentration'],
      ),
      doseFlow: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dose_flow'],
      ),
      doseMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dose_minutes'],
      ),
      doseDropsPerMl: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}dose_drops_per_ml'],
      ),
      productName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}product_name'],
      ),
      productCategory: $AidGivenTableTable.$converterproductCategoryn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}product_category'],
        ),
      ),
    );
  }

  @override
  $AidGivenTableTable createAlias(String alias) {
    return $AidGivenTableTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $convertercreatedAt =
      const UtcConverter();
  static TypeConverter<DateTime, int> $converterupdatedAt =
      const UtcConverter();
  static TypeConverter<DateTime, int> $converterdeletedAt =
      const UtcConverter();
  static TypeConverter<DateTime?, int?> $converterdeletedAtn =
      NullAwareTypeConverter.wrap($converterdeletedAt);
  static JsonTypeConverter2<DoseUnit, String, String> $converterdoseUnit =
      const EnumNameConverter<DoseUnit>(DoseUnit.values);
  static JsonTypeConverter2<DoseUnit?, String?, String?> $converterdoseUnitn =
      JsonTypeConverter2.asNullable($converterdoseUnit);
  static TypeConverter<DateTime, int> $convertergivenAt = const UtcConverter();
  static TypeConverter<DateTime, int> $converterendedAt = const UtcConverter();
  static TypeConverter<DateTime?, int?> $converterendedAtn =
      NullAwareTypeConverter.wrap($converterendedAt);
  static JsonTypeConverter2<Tolerance, String, String> $convertertolerance =
      const EnumNameConverter<Tolerance>(Tolerance.values);
  static JsonTypeConverter2<Tolerance?, String?, String?> $convertertolerancen =
      JsonTypeConverter2.asNullable($convertertolerance);
  static JsonTypeConverter2<PlanCategory, String, String>
  $converterproductCategory = const EnumNameConverter<PlanCategory>(
    PlanCategory.values,
  );
  static JsonTypeConverter2<PlanCategory?, String?, String?>
  $converterproductCategoryn = JsonTypeConverter2.asNullable(
    $converterproductCategory,
  );
}

class AidGivenTableCompanion extends UpdateCompanion<AidGiven> {
  final Value<String> childId;
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> revision;
  final Value<String> deviceId;
  final Value<String?> author;
  final Value<DateTime?> deletedAt;
  final Value<String?> doseAmount;
  final Value<DoseUnit?> doseUnit;
  final Value<String?> doseConcentration;
  final Value<String?> doseFlow;
  final Value<String?> doseMinutes;
  final Value<double?> doseDropsPerMl;
  final Value<String> episodeId;
  final Value<String?> planItemId;
  final Value<String?> freeText;
  final Value<String?> actualAmount;
  final Value<DateTime> givenAt;
  final Value<int> givenAtOffset;
  final Value<DateTime?> endedAt;
  final Value<int?> endedAtOffset;
  final Value<Tolerance?> tolerance;
  final Value<String?> stopReason;
  final Value<String?> afterEffects;
  final Value<String?> productName;
  final Value<PlanCategory?> productCategory;
  final Value<int> rowid;
  const AidGivenTableCompanion({
    this.childId = const Value.absent(),
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.revision = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.author = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.doseAmount = const Value.absent(),
    this.doseUnit = const Value.absent(),
    this.doseConcentration = const Value.absent(),
    this.doseFlow = const Value.absent(),
    this.doseMinutes = const Value.absent(),
    this.doseDropsPerMl = const Value.absent(),
    this.episodeId = const Value.absent(),
    this.planItemId = const Value.absent(),
    this.freeText = const Value.absent(),
    this.actualAmount = const Value.absent(),
    this.givenAt = const Value.absent(),
    this.givenAtOffset = const Value.absent(),
    this.endedAt = const Value.absent(),
    this.endedAtOffset = const Value.absent(),
    this.tolerance = const Value.absent(),
    this.stopReason = const Value.absent(),
    this.afterEffects = const Value.absent(),
    this.productName = const Value.absent(),
    this.productCategory = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AidGivenTableCompanion.insert({
    required String childId,
    required String id,
    required DateTime createdAt,
    required DateTime updatedAt,
    required int revision,
    required String deviceId,
    this.author = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.doseAmount = const Value.absent(),
    this.doseUnit = const Value.absent(),
    this.doseConcentration = const Value.absent(),
    this.doseFlow = const Value.absent(),
    this.doseMinutes = const Value.absent(),
    this.doseDropsPerMl = const Value.absent(),
    required String episodeId,
    this.planItemId = const Value.absent(),
    this.freeText = const Value.absent(),
    this.actualAmount = const Value.absent(),
    required DateTime givenAt,
    required int givenAtOffset,
    this.endedAt = const Value.absent(),
    this.endedAtOffset = const Value.absent(),
    this.tolerance = const Value.absent(),
    this.stopReason = const Value.absent(),
    this.afterEffects = const Value.absent(),
    this.productName = const Value.absent(),
    this.productCategory = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : childId = Value(childId),
       id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       revision = Value(revision),
       deviceId = Value(deviceId),
       episodeId = Value(episodeId),
       givenAt = Value(givenAt),
       givenAtOffset = Value(givenAtOffset);
  static Insertable<AidGiven> custom({
    Expression<String>? childId,
    Expression<String>? id,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? revision,
    Expression<String>? deviceId,
    Expression<String>? author,
    Expression<int>? deletedAt,
    Expression<String>? doseAmount,
    Expression<String>? doseUnit,
    Expression<String>? doseConcentration,
    Expression<String>? doseFlow,
    Expression<String>? doseMinutes,
    Expression<double>? doseDropsPerMl,
    Expression<String>? episodeId,
    Expression<String>? planItemId,
    Expression<String>? freeText,
    Expression<String>? actualAmount,
    Expression<int>? givenAt,
    Expression<int>? givenAtOffset,
    Expression<int>? endedAt,
    Expression<int>? endedAtOffset,
    Expression<String>? tolerance,
    Expression<String>? stopReason,
    Expression<String>? afterEffects,
    Expression<String>? productName,
    Expression<String>? productCategory,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (childId != null) 'child_id': childId,
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (revision != null) 'revision': revision,
      if (deviceId != null) 'device_id': deviceId,
      if (author != null) 'author': author,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (doseAmount != null) 'dose_amount': doseAmount,
      if (doseUnit != null) 'dose_unit': doseUnit,
      if (doseConcentration != null) 'dose_concentration': doseConcentration,
      if (doseFlow != null) 'dose_flow': doseFlow,
      if (doseMinutes != null) 'dose_minutes': doseMinutes,
      if (doseDropsPerMl != null) 'dose_drops_per_ml': doseDropsPerMl,
      if (episodeId != null) 'episode_id': episodeId,
      if (planItemId != null) 'plan_item_id': planItemId,
      if (freeText != null) 'free_text': freeText,
      if (actualAmount != null) 'actual_amount': actualAmount,
      if (givenAt != null) 'given_at': givenAt,
      if (givenAtOffset != null) 'given_at_offset': givenAtOffset,
      if (endedAt != null) 'ended_at': endedAt,
      if (endedAtOffset != null) 'ended_at_offset': endedAtOffset,
      if (tolerance != null) 'tolerance': tolerance,
      if (stopReason != null) 'stop_reason': stopReason,
      if (afterEffects != null) 'after_effects': afterEffects,
      if (productName != null) 'product_name': productName,
      if (productCategory != null) 'product_category': productCategory,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AidGivenTableCompanion copyWith({
    Value<String>? childId,
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? revision,
    Value<String>? deviceId,
    Value<String?>? author,
    Value<DateTime?>? deletedAt,
    Value<String?>? doseAmount,
    Value<DoseUnit?>? doseUnit,
    Value<String?>? doseConcentration,
    Value<String?>? doseFlow,
    Value<String?>? doseMinutes,
    Value<double?>? doseDropsPerMl,
    Value<String>? episodeId,
    Value<String?>? planItemId,
    Value<String?>? freeText,
    Value<String?>? actualAmount,
    Value<DateTime>? givenAt,
    Value<int>? givenAtOffset,
    Value<DateTime?>? endedAt,
    Value<int?>? endedAtOffset,
    Value<Tolerance?>? tolerance,
    Value<String?>? stopReason,
    Value<String?>? afterEffects,
    Value<String?>? productName,
    Value<PlanCategory?>? productCategory,
    Value<int>? rowid,
  }) {
    return AidGivenTableCompanion(
      childId: childId ?? this.childId,
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      revision: revision ?? this.revision,
      deviceId: deviceId ?? this.deviceId,
      author: author ?? this.author,
      deletedAt: deletedAt ?? this.deletedAt,
      doseAmount: doseAmount ?? this.doseAmount,
      doseUnit: doseUnit ?? this.doseUnit,
      doseConcentration: doseConcentration ?? this.doseConcentration,
      doseFlow: doseFlow ?? this.doseFlow,
      doseMinutes: doseMinutes ?? this.doseMinutes,
      doseDropsPerMl: doseDropsPerMl ?? this.doseDropsPerMl,
      episodeId: episodeId ?? this.episodeId,
      planItemId: planItemId ?? this.planItemId,
      freeText: freeText ?? this.freeText,
      actualAmount: actualAmount ?? this.actualAmount,
      givenAt: givenAt ?? this.givenAt,
      givenAtOffset: givenAtOffset ?? this.givenAtOffset,
      endedAt: endedAt ?? this.endedAt,
      endedAtOffset: endedAtOffset ?? this.endedAtOffset,
      tolerance: tolerance ?? this.tolerance,
      stopReason: stopReason ?? this.stopReason,
      afterEffects: afterEffects ?? this.afterEffects,
      productName: productName ?? this.productName,
      productCategory: productCategory ?? this.productCategory,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (childId.present) {
      map['child_id'] = Variable<String>(childId.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(
        $AidGivenTableTable.$convertercreatedAt.toSql(createdAt.value),
      );
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(
        $AidGivenTableTable.$converterupdatedAt.toSql(updatedAt.value),
      );
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (author.present) {
      map['author'] = Variable<String>(author.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(
        $AidGivenTableTable.$converterdeletedAtn.toSql(deletedAt.value),
      );
    }
    if (doseAmount.present) {
      map['dose_amount'] = Variable<String>(doseAmount.value);
    }
    if (doseUnit.present) {
      map['dose_unit'] = Variable<String>(
        $AidGivenTableTable.$converterdoseUnitn.toSql(doseUnit.value),
      );
    }
    if (doseConcentration.present) {
      map['dose_concentration'] = Variable<String>(doseConcentration.value);
    }
    if (doseFlow.present) {
      map['dose_flow'] = Variable<String>(doseFlow.value);
    }
    if (doseMinutes.present) {
      map['dose_minutes'] = Variable<String>(doseMinutes.value);
    }
    if (doseDropsPerMl.present) {
      map['dose_drops_per_ml'] = Variable<double>(doseDropsPerMl.value);
    }
    if (episodeId.present) {
      map['episode_id'] = Variable<String>(episodeId.value);
    }
    if (planItemId.present) {
      map['plan_item_id'] = Variable<String>(planItemId.value);
    }
    if (freeText.present) {
      map['free_text'] = Variable<String>(freeText.value);
    }
    if (actualAmount.present) {
      map['actual_amount'] = Variable<String>(actualAmount.value);
    }
    if (givenAt.present) {
      map['given_at'] = Variable<int>(
        $AidGivenTableTable.$convertergivenAt.toSql(givenAt.value),
      );
    }
    if (givenAtOffset.present) {
      map['given_at_offset'] = Variable<int>(givenAtOffset.value);
    }
    if (endedAt.present) {
      map['ended_at'] = Variable<int>(
        $AidGivenTableTable.$converterendedAtn.toSql(endedAt.value),
      );
    }
    if (endedAtOffset.present) {
      map['ended_at_offset'] = Variable<int>(endedAtOffset.value);
    }
    if (tolerance.present) {
      map['tolerance'] = Variable<String>(
        $AidGivenTableTable.$convertertolerancen.toSql(tolerance.value),
      );
    }
    if (stopReason.present) {
      map['stop_reason'] = Variable<String>(stopReason.value);
    }
    if (afterEffects.present) {
      map['after_effects'] = Variable<String>(afterEffects.value);
    }
    if (productName.present) {
      map['product_name'] = Variable<String>(productName.value);
    }
    if (productCategory.present) {
      map['product_category'] = Variable<String>(
        $AidGivenTableTable.$converterproductCategoryn.toSql(
          productCategory.value,
        ),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AidGivenTableCompanion(')
          ..write('childId: $childId, ')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('revision: $revision, ')
          ..write('deviceId: $deviceId, ')
          ..write('author: $author, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('doseAmount: $doseAmount, ')
          ..write('doseUnit: $doseUnit, ')
          ..write('doseConcentration: $doseConcentration, ')
          ..write('doseFlow: $doseFlow, ')
          ..write('doseMinutes: $doseMinutes, ')
          ..write('doseDropsPerMl: $doseDropsPerMl, ')
          ..write('episodeId: $episodeId, ')
          ..write('planItemId: $planItemId, ')
          ..write('freeText: $freeText, ')
          ..write('actualAmount: $actualAmount, ')
          ..write('givenAt: $givenAt, ')
          ..write('givenAtOffset: $givenAtOffset, ')
          ..write('endedAt: $endedAt, ')
          ..write('endedAtOffset: $endedAtOffset, ')
          ..write('tolerance: $tolerance, ')
          ..write('stopReason: $stopReason, ')
          ..write('afterEffects: $afterEffects, ')
          ..write('productName: $productName, ')
          ..write('productCategory: $productCategory, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DayEntriesTable extends DayEntries
    with TableInfo<$DayEntriesTable, DayEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DayEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _childIdMeta = const VerificationMeta(
    'childId',
  );
  @override
  late final GeneratedColumn<String> childId = GeneratedColumn<String>(
    'child_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES children (id)',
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
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> createdAt =
      GeneratedColumn<int>(
        'created_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($DayEntriesTable.$convertercreatedAt);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> updatedAt =
      GeneratedColumn<int>(
        'updated_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($DayEntriesTable.$converterupdatedAt);
  static const VerificationMeta _revisionMeta = const VerificationMeta(
    'revision',
  );
  @override
  late final GeneratedColumn<int> revision = GeneratedColumn<int>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, int> deletedAt =
      GeneratedColumn<int>(
        'deleted_at',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($DayEntriesTable.$converterdeletedAtn);
  @override
  late final GeneratedColumnWithTypeConverter<Day, String> day =
      GeneratedColumn<String>(
        'day',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Day>($DayEntriesTable.$converterday);
  @override
  late final GeneratedColumnWithTypeConverter<EpisodeDayStatus?, String>
  episodeStatus = GeneratedColumn<String>(
    'episode_status',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<EpisodeDayStatus?>($DayEntriesTable.$converterepisodeStatusn);
  @override
  late final GeneratedColumnWithTypeConverter<OverallState?, String> overall =
      GeneratedColumn<String>(
        'overall',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<OverallState?>($DayEntriesTable.$converteroveralln);
  @override
  late final GeneratedColumnWithTypeConverter<UsualLevel?, String> walking =
      GeneratedColumn<String>(
        'walking',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<UsualLevel?>($DayEntriesTable.$converterwalkingn);
  @override
  late final GeneratedColumnWithTypeConverter<UsualLevel?, String> speech =
      GeneratedColumn<String>(
        'speech',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<UsualLevel?>($DayEntriesTable.$converterspeechn);
  @override
  late final GeneratedColumnWithTypeConverter<UsualLevel?, String> eating =
      GeneratedColumn<String>(
        'eating',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<UsualLevel?>($DayEntriesTable.$convertereatingn);
  @override
  late final GeneratedColumnWithTypeConverter<UsualLevel?, String> mood =
      GeneratedColumn<String>(
        'mood',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<UsualLevel?>($DayEntriesTable.$convertermoodn);
  static const VerificationMeta _sleepHoursMeta = const VerificationMeta(
    'sleepHours',
  );
  @override
  late final GeneratedColumn<double> sleepHours = GeneratedColumn<double>(
    'sleep_hours',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _awakeningsMeta = const VerificationMeta(
    'awakenings',
  );
  @override
  late final GeneratedColumn<int> awakenings = GeneratedColumn<int>(
    'awakenings',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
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
  @override
  late final GeneratedColumnWithTypeConverter<StateGrade?, String> fatigue =
      GeneratedColumn<String>(
        'fatigue',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<StateGrade?>($DayEntriesTable.$converterfatiguen);
  static const VerificationMeta _fallsMeta = const VerificationMeta('falls');
  @override
  late final GeneratedColumn<int> falls = GeneratedColumn<int>(
    'falls',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _chokingMeta = const VerificationMeta(
    'choking',
  );
  @override
  late final GeneratedColumn<int> choking = GeneratedColumn<int>(
    'choking',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Answer?, String> bowelMovement =
      GeneratedColumn<String>(
        'bowel_movement',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<Answer?>($DayEntriesTable.$converterbowelMovementn);
  @override
  late final GeneratedColumnWithTypeConverter<Answer?, String> vomiting =
      GeneratedColumn<String>(
        'vomiting',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<Answer?>($DayEntriesTable.$convertervomitingn);
  @override
  late final GeneratedColumnWithTypeConverter<StateGrade?, String> pain =
      GeneratedColumn<String>(
        'pain',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<StateGrade?>($DayEntriesTable.$converterpainn);
  @override
  late final GeneratedColumnWithTypeConverter<
    Map<String, EpisodeDayStatus>?,
    String
  >
  statusDecision =
      GeneratedColumn<String>(
        'status_decision',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<Map<String, EpisodeDayStatus>?>(
        $DayEntriesTable.$converterstatusDecisionn,
      );
  @override
  List<GeneratedColumn> get $columns => [
    childId,
    id,
    createdAt,
    updatedAt,
    revision,
    deviceId,
    author,
    deletedAt,
    day,
    episodeStatus,
    overall,
    walking,
    speech,
    eating,
    mood,
    sleepHours,
    awakenings,
    note,
    fatigue,
    falls,
    choking,
    bowelMovement,
    vomiting,
    pain,
    statusDecision,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'day_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<DayEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('child_id')) {
      context.handle(
        _childIdMeta,
        childId.isAcceptableOrUnknown(data['child_id']!, _childIdMeta),
      );
    } else if (isInserting) {
      context.missing(_childIdMeta);
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('revision')) {
      context.handle(
        _revisionMeta,
        revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta),
      );
    } else if (isInserting) {
      context.missing(_revisionMeta);
    }
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
    }
    if (data.containsKey('author')) {
      context.handle(
        _authorMeta,
        author.isAcceptableOrUnknown(data['author']!, _authorMeta),
      );
    }
    if (data.containsKey('sleep_hours')) {
      context.handle(
        _sleepHoursMeta,
        sleepHours.isAcceptableOrUnknown(data['sleep_hours']!, _sleepHoursMeta),
      );
    }
    if (data.containsKey('awakenings')) {
      context.handle(
        _awakeningsMeta,
        awakenings.isAcceptableOrUnknown(data['awakenings']!, _awakeningsMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('falls')) {
      context.handle(
        _fallsMeta,
        falls.isAcceptableOrUnknown(data['falls']!, _fallsMeta),
      );
    }
    if (data.containsKey('choking')) {
      context.handle(
        _chokingMeta,
        choking.isAcceptableOrUnknown(data['choking']!, _chokingMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DayEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DayEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      childId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}child_id'],
      )!,
      createdAt: $DayEntriesTable.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}created_at'],
        )!,
      ),
      updatedAt: $DayEntriesTable.$converterupdatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}updated_at'],
        )!,
      ),
      revision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}revision'],
      )!,
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      )!,
      author: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author'],
      ),
      deletedAt: $DayEntriesTable.$converterdeletedAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}deleted_at'],
        ),
      ),
      day: $DayEntriesTable.$converterday.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}day'],
        )!,
      ),
      episodeStatus: $DayEntriesTable.$converterepisodeStatusn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}episode_status'],
        ),
      ),
      overall: $DayEntriesTable.$converteroveralln.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}overall'],
        ),
      ),
      walking: $DayEntriesTable.$converterwalkingn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}walking'],
        ),
      ),
      speech: $DayEntriesTable.$converterspeechn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}speech'],
        ),
      ),
      eating: $DayEntriesTable.$convertereatingn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}eating'],
        ),
      ),
      mood: $DayEntriesTable.$convertermoodn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}mood'],
        ),
      ),
      sleepHours: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}sleep_hours'],
      ),
      awakenings: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}awakenings'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      fatigue: $DayEntriesTable.$converterfatiguen.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}fatigue'],
        ),
      ),
      falls: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}falls'],
      ),
      choking: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}choking'],
      ),
      bowelMovement: $DayEntriesTable.$converterbowelMovementn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}bowel_movement'],
        ),
      ),
      vomiting: $DayEntriesTable.$convertervomitingn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}vomiting'],
        ),
      ),
      pain: $DayEntriesTable.$converterpainn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}pain'],
        ),
      ),
      statusDecision: $DayEntriesTable.$converterstatusDecisionn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status_decision'],
        ),
      ),
    );
  }

  @override
  $DayEntriesTable createAlias(String alias) {
    return $DayEntriesTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $convertercreatedAt =
      const UtcConverter();
  static TypeConverter<DateTime, int> $converterupdatedAt =
      const UtcConverter();
  static TypeConverter<DateTime, int> $converterdeletedAt =
      const UtcConverter();
  static TypeConverter<DateTime?, int?> $converterdeletedAtn =
      NullAwareTypeConverter.wrap($converterdeletedAt);
  static TypeConverter<Day, String> $converterday = const DayConverter();
  static JsonTypeConverter2<EpisodeDayStatus, String, String>
  $converterepisodeStatus = const EnumNameConverter<EpisodeDayStatus>(
    EpisodeDayStatus.values,
  );
  static JsonTypeConverter2<EpisodeDayStatus?, String?, String?>
  $converterepisodeStatusn = JsonTypeConverter2.asNullable(
    $converterepisodeStatus,
  );
  static JsonTypeConverter2<OverallState, String, String> $converteroverall =
      const EnumNameConverter<OverallState>(OverallState.values);
  static JsonTypeConverter2<OverallState?, String?, String?>
  $converteroveralln = JsonTypeConverter2.asNullable($converteroverall);
  static JsonTypeConverter2<UsualLevel, String, String> $converterwalking =
      const EnumNameConverter<UsualLevel>(UsualLevel.values);
  static JsonTypeConverter2<UsualLevel?, String?, String?> $converterwalkingn =
      JsonTypeConverter2.asNullable($converterwalking);
  static JsonTypeConverter2<UsualLevel, String, String> $converterspeech =
      const EnumNameConverter<UsualLevel>(UsualLevel.values);
  static JsonTypeConverter2<UsualLevel?, String?, String?> $converterspeechn =
      JsonTypeConverter2.asNullable($converterspeech);
  static JsonTypeConverter2<UsualLevel, String, String> $convertereating =
      const EnumNameConverter<UsualLevel>(UsualLevel.values);
  static JsonTypeConverter2<UsualLevel?, String?, String?> $convertereatingn =
      JsonTypeConverter2.asNullable($convertereating);
  static JsonTypeConverter2<UsualLevel, String, String> $convertermood =
      const EnumNameConverter<UsualLevel>(UsualLevel.values);
  static JsonTypeConverter2<UsualLevel?, String?, String?> $convertermoodn =
      JsonTypeConverter2.asNullable($convertermood);
  static JsonTypeConverter2<StateGrade, String, String> $converterfatigue =
      const EnumNameConverter<StateGrade>(StateGrade.values);
  static JsonTypeConverter2<StateGrade?, String?, String?> $converterfatiguen =
      JsonTypeConverter2.asNullable($converterfatigue);
  static JsonTypeConverter2<Answer, String, String> $converterbowelMovement =
      const EnumNameConverter<Answer>(Answer.values);
  static JsonTypeConverter2<Answer?, String?, String?>
  $converterbowelMovementn = JsonTypeConverter2.asNullable(
    $converterbowelMovement,
  );
  static JsonTypeConverter2<Answer, String, String> $convertervomiting =
      const EnumNameConverter<Answer>(Answer.values);
  static JsonTypeConverter2<Answer?, String?, String?> $convertervomitingn =
      JsonTypeConverter2.asNullable($convertervomiting);
  static JsonTypeConverter2<StateGrade, String, String> $converterpain =
      const EnumNameConverter<StateGrade>(StateGrade.values);
  static JsonTypeConverter2<StateGrade?, String?, String?> $converterpainn =
      JsonTypeConverter2.asNullable($converterpain);
  static TypeConverter<Map<String, EpisodeDayStatus>, String>
  $converterstatusDecision = const StatusDecisionConverter();
  static TypeConverter<Map<String, EpisodeDayStatus>?, String?>
  $converterstatusDecisionn = NullAwareTypeConverter.wrap(
    $converterstatusDecision,
  );
}

class DayEntriesCompanion extends UpdateCompanion<DayEntry> {
  final Value<String> childId;
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> revision;
  final Value<String> deviceId;
  final Value<String?> author;
  final Value<DateTime?> deletedAt;
  final Value<Day> day;
  final Value<EpisodeDayStatus?> episodeStatus;
  final Value<OverallState?> overall;
  final Value<UsualLevel?> walking;
  final Value<UsualLevel?> speech;
  final Value<UsualLevel?> eating;
  final Value<UsualLevel?> mood;
  final Value<double?> sleepHours;
  final Value<int?> awakenings;
  final Value<String?> note;
  final Value<StateGrade?> fatigue;
  final Value<int?> falls;
  final Value<int?> choking;
  final Value<Answer?> bowelMovement;
  final Value<Answer?> vomiting;
  final Value<StateGrade?> pain;
  final Value<Map<String, EpisodeDayStatus>?> statusDecision;
  final Value<int> rowid;
  const DayEntriesCompanion({
    this.childId = const Value.absent(),
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.revision = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.author = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.day = const Value.absent(),
    this.episodeStatus = const Value.absent(),
    this.overall = const Value.absent(),
    this.walking = const Value.absent(),
    this.speech = const Value.absent(),
    this.eating = const Value.absent(),
    this.mood = const Value.absent(),
    this.sleepHours = const Value.absent(),
    this.awakenings = const Value.absent(),
    this.note = const Value.absent(),
    this.fatigue = const Value.absent(),
    this.falls = const Value.absent(),
    this.choking = const Value.absent(),
    this.bowelMovement = const Value.absent(),
    this.vomiting = const Value.absent(),
    this.pain = const Value.absent(),
    this.statusDecision = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DayEntriesCompanion.insert({
    required String childId,
    required String id,
    required DateTime createdAt,
    required DateTime updatedAt,
    required int revision,
    required String deviceId,
    this.author = const Value.absent(),
    this.deletedAt = const Value.absent(),
    required Day day,
    this.episodeStatus = const Value.absent(),
    this.overall = const Value.absent(),
    this.walking = const Value.absent(),
    this.speech = const Value.absent(),
    this.eating = const Value.absent(),
    this.mood = const Value.absent(),
    this.sleepHours = const Value.absent(),
    this.awakenings = const Value.absent(),
    this.note = const Value.absent(),
    this.fatigue = const Value.absent(),
    this.falls = const Value.absent(),
    this.choking = const Value.absent(),
    this.bowelMovement = const Value.absent(),
    this.vomiting = const Value.absent(),
    this.pain = const Value.absent(),
    this.statusDecision = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : childId = Value(childId),
       id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       revision = Value(revision),
       deviceId = Value(deviceId),
       day = Value(day);
  static Insertable<DayEntry> custom({
    Expression<String>? childId,
    Expression<String>? id,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? revision,
    Expression<String>? deviceId,
    Expression<String>? author,
    Expression<int>? deletedAt,
    Expression<String>? day,
    Expression<String>? episodeStatus,
    Expression<String>? overall,
    Expression<String>? walking,
    Expression<String>? speech,
    Expression<String>? eating,
    Expression<String>? mood,
    Expression<double>? sleepHours,
    Expression<int>? awakenings,
    Expression<String>? note,
    Expression<String>? fatigue,
    Expression<int>? falls,
    Expression<int>? choking,
    Expression<String>? bowelMovement,
    Expression<String>? vomiting,
    Expression<String>? pain,
    Expression<String>? statusDecision,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (childId != null) 'child_id': childId,
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (revision != null) 'revision': revision,
      if (deviceId != null) 'device_id': deviceId,
      if (author != null) 'author': author,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (day != null) 'day': day,
      if (episodeStatus != null) 'episode_status': episodeStatus,
      if (overall != null) 'overall': overall,
      if (walking != null) 'walking': walking,
      if (speech != null) 'speech': speech,
      if (eating != null) 'eating': eating,
      if (mood != null) 'mood': mood,
      if (sleepHours != null) 'sleep_hours': sleepHours,
      if (awakenings != null) 'awakenings': awakenings,
      if (note != null) 'note': note,
      if (fatigue != null) 'fatigue': fatigue,
      if (falls != null) 'falls': falls,
      if (choking != null) 'choking': choking,
      if (bowelMovement != null) 'bowel_movement': bowelMovement,
      if (vomiting != null) 'vomiting': vomiting,
      if (pain != null) 'pain': pain,
      if (statusDecision != null) 'status_decision': statusDecision,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DayEntriesCompanion copyWith({
    Value<String>? childId,
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? revision,
    Value<String>? deviceId,
    Value<String?>? author,
    Value<DateTime?>? deletedAt,
    Value<Day>? day,
    Value<EpisodeDayStatus?>? episodeStatus,
    Value<OverallState?>? overall,
    Value<UsualLevel?>? walking,
    Value<UsualLevel?>? speech,
    Value<UsualLevel?>? eating,
    Value<UsualLevel?>? mood,
    Value<double?>? sleepHours,
    Value<int?>? awakenings,
    Value<String?>? note,
    Value<StateGrade?>? fatigue,
    Value<int?>? falls,
    Value<int?>? choking,
    Value<Answer?>? bowelMovement,
    Value<Answer?>? vomiting,
    Value<StateGrade?>? pain,
    Value<Map<String, EpisodeDayStatus>?>? statusDecision,
    Value<int>? rowid,
  }) {
    return DayEntriesCompanion(
      childId: childId ?? this.childId,
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      revision: revision ?? this.revision,
      deviceId: deviceId ?? this.deviceId,
      author: author ?? this.author,
      deletedAt: deletedAt ?? this.deletedAt,
      day: day ?? this.day,
      episodeStatus: episodeStatus ?? this.episodeStatus,
      overall: overall ?? this.overall,
      walking: walking ?? this.walking,
      speech: speech ?? this.speech,
      eating: eating ?? this.eating,
      mood: mood ?? this.mood,
      sleepHours: sleepHours ?? this.sleepHours,
      awakenings: awakenings ?? this.awakenings,
      note: note ?? this.note,
      fatigue: fatigue ?? this.fatigue,
      falls: falls ?? this.falls,
      choking: choking ?? this.choking,
      bowelMovement: bowelMovement ?? this.bowelMovement,
      vomiting: vomiting ?? this.vomiting,
      pain: pain ?? this.pain,
      statusDecision: statusDecision ?? this.statusDecision,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (childId.present) {
      map['child_id'] = Variable<String>(childId.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(
        $DayEntriesTable.$convertercreatedAt.toSql(createdAt.value),
      );
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(
        $DayEntriesTable.$converterupdatedAt.toSql(updatedAt.value),
      );
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (author.present) {
      map['author'] = Variable<String>(author.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(
        $DayEntriesTable.$converterdeletedAtn.toSql(deletedAt.value),
      );
    }
    if (day.present) {
      map['day'] = Variable<String>(
        $DayEntriesTable.$converterday.toSql(day.value),
      );
    }
    if (episodeStatus.present) {
      map['episode_status'] = Variable<String>(
        $DayEntriesTable.$converterepisodeStatusn.toSql(episodeStatus.value),
      );
    }
    if (overall.present) {
      map['overall'] = Variable<String>(
        $DayEntriesTable.$converteroveralln.toSql(overall.value),
      );
    }
    if (walking.present) {
      map['walking'] = Variable<String>(
        $DayEntriesTable.$converterwalkingn.toSql(walking.value),
      );
    }
    if (speech.present) {
      map['speech'] = Variable<String>(
        $DayEntriesTable.$converterspeechn.toSql(speech.value),
      );
    }
    if (eating.present) {
      map['eating'] = Variable<String>(
        $DayEntriesTable.$convertereatingn.toSql(eating.value),
      );
    }
    if (mood.present) {
      map['mood'] = Variable<String>(
        $DayEntriesTable.$convertermoodn.toSql(mood.value),
      );
    }
    if (sleepHours.present) {
      map['sleep_hours'] = Variable<double>(sleepHours.value);
    }
    if (awakenings.present) {
      map['awakenings'] = Variable<int>(awakenings.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (fatigue.present) {
      map['fatigue'] = Variable<String>(
        $DayEntriesTable.$converterfatiguen.toSql(fatigue.value),
      );
    }
    if (falls.present) {
      map['falls'] = Variable<int>(falls.value);
    }
    if (choking.present) {
      map['choking'] = Variable<int>(choking.value);
    }
    if (bowelMovement.present) {
      map['bowel_movement'] = Variable<String>(
        $DayEntriesTable.$converterbowelMovementn.toSql(bowelMovement.value),
      );
    }
    if (vomiting.present) {
      map['vomiting'] = Variable<String>(
        $DayEntriesTable.$convertervomitingn.toSql(vomiting.value),
      );
    }
    if (pain.present) {
      map['pain'] = Variable<String>(
        $DayEntriesTable.$converterpainn.toSql(pain.value),
      );
    }
    if (statusDecision.present) {
      map['status_decision'] = Variable<String>(
        $DayEntriesTable.$converterstatusDecisionn.toSql(statusDecision.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DayEntriesCompanion(')
          ..write('childId: $childId, ')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('revision: $revision, ')
          ..write('deviceId: $deviceId, ')
          ..write('author: $author, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('day: $day, ')
          ..write('episodeStatus: $episodeStatus, ')
          ..write('overall: $overall, ')
          ..write('walking: $walking, ')
          ..write('speech: $speech, ')
          ..write('eating: $eating, ')
          ..write('mood: $mood, ')
          ..write('sleepHours: $sleepHours, ')
          ..write('awakenings: $awakenings, ')
          ..write('note: $note, ')
          ..write('fatigue: $fatigue, ')
          ..write('falls: $falls, ')
          ..write('choking: $choking, ')
          ..write('bowelMovement: $bowelMovement, ')
          ..write('vomiting: $vomiting, ')
          ..write('pain: $pain, ')
          ..write('statusDecision: $statusDecision, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DayStatesTable extends DayStates
    with TableInfo<$DayStatesTable, DayState> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DayStatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _childIdMeta = const VerificationMeta(
    'childId',
  );
  @override
  late final GeneratedColumn<String> childId = GeneratedColumn<String>(
    'child_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES children (id)',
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
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> createdAt =
      GeneratedColumn<int>(
        'created_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($DayStatesTable.$convertercreatedAt);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> updatedAt =
      GeneratedColumn<int>(
        'updated_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($DayStatesTable.$converterupdatedAt);
  static const VerificationMeta _revisionMeta = const VerificationMeta(
    'revision',
  );
  @override
  late final GeneratedColumn<int> revision = GeneratedColumn<int>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, int> deletedAt =
      GeneratedColumn<int>(
        'deleted_at',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($DayStatesTable.$converterdeletedAtn);
  @override
  late final GeneratedColumnWithTypeConverter<Day, String> day =
      GeneratedColumn<String>(
        'day',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Day>($DayStatesTable.$converterday);
  @override
  late final GeneratedColumnWithTypeConverter<StateKind, String> kind =
      GeneratedColumn<String>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<StateKind>($DayStatesTable.$converterkind);
  @override
  late final GeneratedColumnWithTypeConverter<StateGrade, String> grade =
      GeneratedColumn<String>(
        'grade',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<StateGrade>($DayStatesTable.$convertergrade);
  @override
  late final GeneratedColumnWithTypeConverter<Set<BodyPart>, String> parts =
      GeneratedColumn<String>(
        'parts',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Set<BodyPart>>($DayStatesTable.$converterparts);
  @override
  late final GeneratedColumnWithTypeConverter<Set<DayPart>, String> dayParts =
      GeneratedColumn<String>(
        'day_parts',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Set<DayPart>>($DayStatesTable.$converterdayParts);
  @override
  List<GeneratedColumn> get $columns => [
    childId,
    id,
    createdAt,
    updatedAt,
    revision,
    deviceId,
    author,
    deletedAt,
    day,
    kind,
    grade,
    parts,
    dayParts,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'day_states';
  @override
  VerificationContext validateIntegrity(
    Insertable<DayState> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('child_id')) {
      context.handle(
        _childIdMeta,
        childId.isAcceptableOrUnknown(data['child_id']!, _childIdMeta),
      );
    } else if (isInserting) {
      context.missing(_childIdMeta);
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('revision')) {
      context.handle(
        _revisionMeta,
        revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta),
      );
    } else if (isInserting) {
      context.missing(_revisionMeta);
    }
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
    }
    if (data.containsKey('author')) {
      context.handle(
        _authorMeta,
        author.isAcceptableOrUnknown(data['author']!, _authorMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DayState map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DayState(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      childId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}child_id'],
      )!,
      createdAt: $DayStatesTable.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}created_at'],
        )!,
      ),
      updatedAt: $DayStatesTable.$converterupdatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}updated_at'],
        )!,
      ),
      revision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}revision'],
      )!,
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      )!,
      author: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author'],
      ),
      deletedAt: $DayStatesTable.$converterdeletedAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}deleted_at'],
        ),
      ),
      day: $DayStatesTable.$converterday.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}day'],
        )!,
      ),
      kind: $DayStatesTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kind'],
        )!,
      ),
      grade: $DayStatesTable.$convertergrade.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}grade'],
        )!,
      ),
      parts: $DayStatesTable.$converterparts.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}parts'],
        )!,
      ),
      dayParts: $DayStatesTable.$converterdayParts.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}day_parts'],
        )!,
      ),
    );
  }

  @override
  $DayStatesTable createAlias(String alias) {
    return $DayStatesTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $convertercreatedAt =
      const UtcConverter();
  static TypeConverter<DateTime, int> $converterupdatedAt =
      const UtcConverter();
  static TypeConverter<DateTime, int> $converterdeletedAt =
      const UtcConverter();
  static TypeConverter<DateTime?, int?> $converterdeletedAtn =
      NullAwareTypeConverter.wrap($converterdeletedAt);
  static TypeConverter<Day, String> $converterday = const DayConverter();
  static JsonTypeConverter2<StateKind, String, String> $converterkind =
      const EnumNameConverter<StateKind>(StateKind.values);
  static JsonTypeConverter2<StateGrade, String, String> $convertergrade =
      const EnumNameConverter<StateGrade>(StateGrade.values);
  static TypeConverter<Set<BodyPart>, String> $converterparts =
      bodyPartsConverter;
  static TypeConverter<Set<DayPart>, String> $converterdayParts =
      dayPartsConverter;
}

class DayStatesCompanion extends UpdateCompanion<DayState> {
  final Value<String> childId;
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> revision;
  final Value<String> deviceId;
  final Value<String?> author;
  final Value<DateTime?> deletedAt;
  final Value<Day> day;
  final Value<StateKind> kind;
  final Value<StateGrade> grade;
  final Value<Set<BodyPart>> parts;
  final Value<Set<DayPart>> dayParts;
  final Value<int> rowid;
  const DayStatesCompanion({
    this.childId = const Value.absent(),
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.revision = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.author = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.day = const Value.absent(),
    this.kind = const Value.absent(),
    this.grade = const Value.absent(),
    this.parts = const Value.absent(),
    this.dayParts = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DayStatesCompanion.insert({
    required String childId,
    required String id,
    required DateTime createdAt,
    required DateTime updatedAt,
    required int revision,
    required String deviceId,
    this.author = const Value.absent(),
    this.deletedAt = const Value.absent(),
    required Day day,
    required StateKind kind,
    required StateGrade grade,
    required Set<BodyPart> parts,
    required Set<DayPart> dayParts,
    this.rowid = const Value.absent(),
  }) : childId = Value(childId),
       id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       revision = Value(revision),
       deviceId = Value(deviceId),
       day = Value(day),
       kind = Value(kind),
       grade = Value(grade),
       parts = Value(parts),
       dayParts = Value(dayParts);
  static Insertable<DayState> custom({
    Expression<String>? childId,
    Expression<String>? id,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? revision,
    Expression<String>? deviceId,
    Expression<String>? author,
    Expression<int>? deletedAt,
    Expression<String>? day,
    Expression<String>? kind,
    Expression<String>? grade,
    Expression<String>? parts,
    Expression<String>? dayParts,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (childId != null) 'child_id': childId,
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (revision != null) 'revision': revision,
      if (deviceId != null) 'device_id': deviceId,
      if (author != null) 'author': author,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (day != null) 'day': day,
      if (kind != null) 'kind': kind,
      if (grade != null) 'grade': grade,
      if (parts != null) 'parts': parts,
      if (dayParts != null) 'day_parts': dayParts,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DayStatesCompanion copyWith({
    Value<String>? childId,
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? revision,
    Value<String>? deviceId,
    Value<String?>? author,
    Value<DateTime?>? deletedAt,
    Value<Day>? day,
    Value<StateKind>? kind,
    Value<StateGrade>? grade,
    Value<Set<BodyPart>>? parts,
    Value<Set<DayPart>>? dayParts,
    Value<int>? rowid,
  }) {
    return DayStatesCompanion(
      childId: childId ?? this.childId,
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      revision: revision ?? this.revision,
      deviceId: deviceId ?? this.deviceId,
      author: author ?? this.author,
      deletedAt: deletedAt ?? this.deletedAt,
      day: day ?? this.day,
      kind: kind ?? this.kind,
      grade: grade ?? this.grade,
      parts: parts ?? this.parts,
      dayParts: dayParts ?? this.dayParts,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (childId.present) {
      map['child_id'] = Variable<String>(childId.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(
        $DayStatesTable.$convertercreatedAt.toSql(createdAt.value),
      );
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(
        $DayStatesTable.$converterupdatedAt.toSql(updatedAt.value),
      );
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (author.present) {
      map['author'] = Variable<String>(author.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(
        $DayStatesTable.$converterdeletedAtn.toSql(deletedAt.value),
      );
    }
    if (day.present) {
      map['day'] = Variable<String>(
        $DayStatesTable.$converterday.toSql(day.value),
      );
    }
    if (kind.present) {
      map['kind'] = Variable<String>(
        $DayStatesTable.$converterkind.toSql(kind.value),
      );
    }
    if (grade.present) {
      map['grade'] = Variable<String>(
        $DayStatesTable.$convertergrade.toSql(grade.value),
      );
    }
    if (parts.present) {
      map['parts'] = Variable<String>(
        $DayStatesTable.$converterparts.toSql(parts.value),
      );
    }
    if (dayParts.present) {
      map['day_parts'] = Variable<String>(
        $DayStatesTable.$converterdayParts.toSql(dayParts.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DayStatesCompanion(')
          ..write('childId: $childId, ')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('revision: $revision, ')
          ..write('deviceId: $deviceId, ')
          ..write('author: $author, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('day: $day, ')
          ..write('kind: $kind, ')
          ..write('grade: $grade, ')
          ..write('parts: $parts, ')
          ..write('dayParts: $dayParts, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ExposuresTable extends Exposures
    with TableInfo<$ExposuresTable, Exposure> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExposuresTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _childIdMeta = const VerificationMeta(
    'childId',
  );
  @override
  late final GeneratedColumn<String> childId = GeneratedColumn<String>(
    'child_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES children (id)',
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
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> createdAt =
      GeneratedColumn<int>(
        'created_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($ExposuresTable.$convertercreatedAt);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> updatedAt =
      GeneratedColumn<int>(
        'updated_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($ExposuresTable.$converterupdatedAt);
  static const VerificationMeta _revisionMeta = const VerificationMeta(
    'revision',
  );
  @override
  late final GeneratedColumn<int> revision = GeneratedColumn<int>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, int> deletedAt =
      GeneratedColumn<int>(
        'deleted_at',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($ExposuresTable.$converterdeletedAtn);
  @override
  late final GeneratedColumnWithTypeConverter<Day, String> day =
      GeneratedColumn<String>(
        'day',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Day>($ExposuresTable.$converterday);
  static const VerificationMeta _factorMeta = const VerificationMeta('factor');
  @override
  late final GeneratedColumn<String> factor = GeneratedColumn<String>(
    'factor',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<ClockTime?, String> time =
      GeneratedColumn<String>(
        'time',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<ClockTime?>($ExposuresTable.$convertertimen);
  @override
  List<GeneratedColumn> get $columns => [
    childId,
    id,
    createdAt,
    updatedAt,
    revision,
    deviceId,
    author,
    deletedAt,
    day,
    factor,
    time,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'exposures';
  @override
  VerificationContext validateIntegrity(
    Insertable<Exposure> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('child_id')) {
      context.handle(
        _childIdMeta,
        childId.isAcceptableOrUnknown(data['child_id']!, _childIdMeta),
      );
    } else if (isInserting) {
      context.missing(_childIdMeta);
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('revision')) {
      context.handle(
        _revisionMeta,
        revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta),
      );
    } else if (isInserting) {
      context.missing(_revisionMeta);
    }
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
    }
    if (data.containsKey('author')) {
      context.handle(
        _authorMeta,
        author.isAcceptableOrUnknown(data['author']!, _authorMeta),
      );
    }
    if (data.containsKey('factor')) {
      context.handle(
        _factorMeta,
        factor.isAcceptableOrUnknown(data['factor']!, _factorMeta),
      );
    } else if (isInserting) {
      context.missing(_factorMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Exposure map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Exposure(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      childId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}child_id'],
      )!,
      createdAt: $ExposuresTable.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}created_at'],
        )!,
      ),
      updatedAt: $ExposuresTable.$converterupdatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}updated_at'],
        )!,
      ),
      revision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}revision'],
      )!,
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      )!,
      author: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author'],
      ),
      deletedAt: $ExposuresTable.$converterdeletedAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}deleted_at'],
        ),
      ),
      day: $ExposuresTable.$converterday.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}day'],
        )!,
      ),
      factor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}factor'],
      )!,
      time: $ExposuresTable.$convertertimen.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}time'],
        ),
      ),
    );
  }

  @override
  $ExposuresTable createAlias(String alias) {
    return $ExposuresTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $convertercreatedAt =
      const UtcConverter();
  static TypeConverter<DateTime, int> $converterupdatedAt =
      const UtcConverter();
  static TypeConverter<DateTime, int> $converterdeletedAt =
      const UtcConverter();
  static TypeConverter<DateTime?, int?> $converterdeletedAtn =
      NullAwareTypeConverter.wrap($converterdeletedAt);
  static TypeConverter<Day, String> $converterday = const DayConverter();
  static TypeConverter<ClockTime, String> $convertertime =
      const ClockTimeConverter();
  static TypeConverter<ClockTime?, String?> $convertertimen =
      NullAwareTypeConverter.wrap($convertertime);
}

class ExposuresCompanion extends UpdateCompanion<Exposure> {
  final Value<String> childId;
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> revision;
  final Value<String> deviceId;
  final Value<String?> author;
  final Value<DateTime?> deletedAt;
  final Value<Day> day;
  final Value<String> factor;
  final Value<ClockTime?> time;
  final Value<int> rowid;
  const ExposuresCompanion({
    this.childId = const Value.absent(),
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.revision = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.author = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.day = const Value.absent(),
    this.factor = const Value.absent(),
    this.time = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ExposuresCompanion.insert({
    required String childId,
    required String id,
    required DateTime createdAt,
    required DateTime updatedAt,
    required int revision,
    required String deviceId,
    this.author = const Value.absent(),
    this.deletedAt = const Value.absent(),
    required Day day,
    required String factor,
    this.time = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : childId = Value(childId),
       id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       revision = Value(revision),
       deviceId = Value(deviceId),
       day = Value(day),
       factor = Value(factor);
  static Insertable<Exposure> custom({
    Expression<String>? childId,
    Expression<String>? id,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? revision,
    Expression<String>? deviceId,
    Expression<String>? author,
    Expression<int>? deletedAt,
    Expression<String>? day,
    Expression<String>? factor,
    Expression<String>? time,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (childId != null) 'child_id': childId,
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (revision != null) 'revision': revision,
      if (deviceId != null) 'device_id': deviceId,
      if (author != null) 'author': author,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (day != null) 'day': day,
      if (factor != null) 'factor': factor,
      if (time != null) 'time': time,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ExposuresCompanion copyWith({
    Value<String>? childId,
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? revision,
    Value<String>? deviceId,
    Value<String?>? author,
    Value<DateTime?>? deletedAt,
    Value<Day>? day,
    Value<String>? factor,
    Value<ClockTime?>? time,
    Value<int>? rowid,
  }) {
    return ExposuresCompanion(
      childId: childId ?? this.childId,
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      revision: revision ?? this.revision,
      deviceId: deviceId ?? this.deviceId,
      author: author ?? this.author,
      deletedAt: deletedAt ?? this.deletedAt,
      day: day ?? this.day,
      factor: factor ?? this.factor,
      time: time ?? this.time,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (childId.present) {
      map['child_id'] = Variable<String>(childId.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(
        $ExposuresTable.$convertercreatedAt.toSql(createdAt.value),
      );
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(
        $ExposuresTable.$converterupdatedAt.toSql(updatedAt.value),
      );
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (author.present) {
      map['author'] = Variable<String>(author.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(
        $ExposuresTable.$converterdeletedAtn.toSql(deletedAt.value),
      );
    }
    if (day.present) {
      map['day'] = Variable<String>(
        $ExposuresTable.$converterday.toSql(day.value),
      );
    }
    if (factor.present) {
      map['factor'] = Variable<String>(factor.value);
    }
    if (time.present) {
      map['time'] = Variable<String>(
        $ExposuresTable.$convertertimen.toSql(time.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExposuresCompanion(')
          ..write('childId: $childId, ')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('revision: $revision, ')
          ..write('deviceId: $deviceId, ')
          ..write('author: $author, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('day: $day, ')
          ..write('factor: $factor, ')
          ..write('time: $time, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PlanChangesTable extends PlanChanges
    with TableInfo<$PlanChangesTable, PlanChange> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlanChangesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _childIdMeta = const VerificationMeta(
    'childId',
  );
  @override
  late final GeneratedColumn<String> childId = GeneratedColumn<String>(
    'child_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES children (id)',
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
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> createdAt =
      GeneratedColumn<int>(
        'created_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($PlanChangesTable.$convertercreatedAt);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> updatedAt =
      GeneratedColumn<int>(
        'updated_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($PlanChangesTable.$converterupdatedAt);
  static const VerificationMeta _revisionMeta = const VerificationMeta(
    'revision',
  );
  @override
  late final GeneratedColumn<int> revision = GeneratedColumn<int>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, int> deletedAt =
      GeneratedColumn<int>(
        'deleted_at',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($PlanChangesTable.$converterdeletedAtn);
  static const VerificationMeta _planItemIdMeta = const VerificationMeta(
    'planItemId',
  );
  @override
  late final GeneratedColumn<String> planItemId = GeneratedColumn<String>(
    'plan_item_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES plan_items (id)',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<Day, String> changedOn =
      GeneratedColumn<String>(
        'changed_on',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Day>($PlanChangesTable.$converterchangedOn);
  @override
  late final GeneratedColumnWithTypeConverter<PlanChangeType, String> type =
      GeneratedColumn<String>(
        'type',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<PlanChangeType>($PlanChangesTable.$convertertype);
  static const VerificationMeta _beforeMeta = const VerificationMeta('before');
  @override
  late final GeneratedColumn<String> before = GeneratedColumn<String>(
    'before',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _afterMeta = const VerificationMeta('after');
  @override
  late final GeneratedColumn<String> after = GeneratedColumn<String>(
    'after',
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
  static const VerificationMeta _previousMeta = const VerificationMeta(
    'previous',
  );
  @override
  late final GeneratedColumn<String> previous = GeneratedColumn<String>(
    'previous',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    childId,
    id,
    createdAt,
    updatedAt,
    revision,
    deviceId,
    author,
    deletedAt,
    planItemId,
    changedOn,
    type,
    before,
    after,
    reason,
    previous,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'plan_changes';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlanChange> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('child_id')) {
      context.handle(
        _childIdMeta,
        childId.isAcceptableOrUnknown(data['child_id']!, _childIdMeta),
      );
    } else if (isInserting) {
      context.missing(_childIdMeta);
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('revision')) {
      context.handle(
        _revisionMeta,
        revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta),
      );
    } else if (isInserting) {
      context.missing(_revisionMeta);
    }
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
    }
    if (data.containsKey('author')) {
      context.handle(
        _authorMeta,
        author.isAcceptableOrUnknown(data['author']!, _authorMeta),
      );
    }
    if (data.containsKey('plan_item_id')) {
      context.handle(
        _planItemIdMeta,
        planItemId.isAcceptableOrUnknown(
          data['plan_item_id']!,
          _planItemIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_planItemIdMeta);
    }
    if (data.containsKey('before')) {
      context.handle(
        _beforeMeta,
        before.isAcceptableOrUnknown(data['before']!, _beforeMeta),
      );
    }
    if (data.containsKey('after')) {
      context.handle(
        _afterMeta,
        after.isAcceptableOrUnknown(data['after']!, _afterMeta),
      );
    }
    if (data.containsKey('reason')) {
      context.handle(
        _reasonMeta,
        reason.isAcceptableOrUnknown(data['reason']!, _reasonMeta),
      );
    }
    if (data.containsKey('previous')) {
      context.handle(
        _previousMeta,
        previous.isAcceptableOrUnknown(data['previous']!, _previousMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PlanChange map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlanChange(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      childId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}child_id'],
      )!,
      createdAt: $PlanChangesTable.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}created_at'],
        )!,
      ),
      updatedAt: $PlanChangesTable.$converterupdatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}updated_at'],
        )!,
      ),
      revision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}revision'],
      )!,
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      )!,
      author: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author'],
      ),
      deletedAt: $PlanChangesTable.$converterdeletedAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}deleted_at'],
        ),
      ),
      planItemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}plan_item_id'],
      )!,
      changedOn: $PlanChangesTable.$converterchangedOn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}changed_on'],
        )!,
      ),
      type: $PlanChangesTable.$convertertype.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}type'],
        )!,
      ),
      before: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}before'],
      ),
      after: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}after'],
      ),
      reason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reason'],
      ),
      previous: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}previous'],
      ),
    );
  }

  @override
  $PlanChangesTable createAlias(String alias) {
    return $PlanChangesTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $convertercreatedAt =
      const UtcConverter();
  static TypeConverter<DateTime, int> $converterupdatedAt =
      const UtcConverter();
  static TypeConverter<DateTime, int> $converterdeletedAt =
      const UtcConverter();
  static TypeConverter<DateTime?, int?> $converterdeletedAtn =
      NullAwareTypeConverter.wrap($converterdeletedAt);
  static TypeConverter<Day, String> $converterchangedOn = const DayConverter();
  static JsonTypeConverter2<PlanChangeType, String, String> $convertertype =
      const EnumNameConverter<PlanChangeType>(PlanChangeType.values);
}

class PlanChangesCompanion extends UpdateCompanion<PlanChange> {
  final Value<String> childId;
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> revision;
  final Value<String> deviceId;
  final Value<String?> author;
  final Value<DateTime?> deletedAt;
  final Value<String> planItemId;
  final Value<Day> changedOn;
  final Value<PlanChangeType> type;
  final Value<String?> before;
  final Value<String?> after;
  final Value<String?> reason;
  final Value<String?> previous;
  final Value<int> rowid;
  const PlanChangesCompanion({
    this.childId = const Value.absent(),
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.revision = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.author = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.planItemId = const Value.absent(),
    this.changedOn = const Value.absent(),
    this.type = const Value.absent(),
    this.before = const Value.absent(),
    this.after = const Value.absent(),
    this.reason = const Value.absent(),
    this.previous = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PlanChangesCompanion.insert({
    required String childId,
    required String id,
    required DateTime createdAt,
    required DateTime updatedAt,
    required int revision,
    required String deviceId,
    this.author = const Value.absent(),
    this.deletedAt = const Value.absent(),
    required String planItemId,
    required Day changedOn,
    required PlanChangeType type,
    this.before = const Value.absent(),
    this.after = const Value.absent(),
    this.reason = const Value.absent(),
    this.previous = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : childId = Value(childId),
       id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       revision = Value(revision),
       deviceId = Value(deviceId),
       planItemId = Value(planItemId),
       changedOn = Value(changedOn),
       type = Value(type);
  static Insertable<PlanChange> custom({
    Expression<String>? childId,
    Expression<String>? id,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? revision,
    Expression<String>? deviceId,
    Expression<String>? author,
    Expression<int>? deletedAt,
    Expression<String>? planItemId,
    Expression<String>? changedOn,
    Expression<String>? type,
    Expression<String>? before,
    Expression<String>? after,
    Expression<String>? reason,
    Expression<String>? previous,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (childId != null) 'child_id': childId,
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (revision != null) 'revision': revision,
      if (deviceId != null) 'device_id': deviceId,
      if (author != null) 'author': author,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (planItemId != null) 'plan_item_id': planItemId,
      if (changedOn != null) 'changed_on': changedOn,
      if (type != null) 'type': type,
      if (before != null) 'before': before,
      if (after != null) 'after': after,
      if (reason != null) 'reason': reason,
      if (previous != null) 'previous': previous,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PlanChangesCompanion copyWith({
    Value<String>? childId,
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? revision,
    Value<String>? deviceId,
    Value<String?>? author,
    Value<DateTime?>? deletedAt,
    Value<String>? planItemId,
    Value<Day>? changedOn,
    Value<PlanChangeType>? type,
    Value<String?>? before,
    Value<String?>? after,
    Value<String?>? reason,
    Value<String?>? previous,
    Value<int>? rowid,
  }) {
    return PlanChangesCompanion(
      childId: childId ?? this.childId,
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      revision: revision ?? this.revision,
      deviceId: deviceId ?? this.deviceId,
      author: author ?? this.author,
      deletedAt: deletedAt ?? this.deletedAt,
      planItemId: planItemId ?? this.planItemId,
      changedOn: changedOn ?? this.changedOn,
      type: type ?? this.type,
      before: before ?? this.before,
      after: after ?? this.after,
      reason: reason ?? this.reason,
      previous: previous ?? this.previous,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (childId.present) {
      map['child_id'] = Variable<String>(childId.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(
        $PlanChangesTable.$convertercreatedAt.toSql(createdAt.value),
      );
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(
        $PlanChangesTable.$converterupdatedAt.toSql(updatedAt.value),
      );
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (author.present) {
      map['author'] = Variable<String>(author.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(
        $PlanChangesTable.$converterdeletedAtn.toSql(deletedAt.value),
      );
    }
    if (planItemId.present) {
      map['plan_item_id'] = Variable<String>(planItemId.value);
    }
    if (changedOn.present) {
      map['changed_on'] = Variable<String>(
        $PlanChangesTable.$converterchangedOn.toSql(changedOn.value),
      );
    }
    if (type.present) {
      map['type'] = Variable<String>(
        $PlanChangesTable.$convertertype.toSql(type.value),
      );
    }
    if (before.present) {
      map['before'] = Variable<String>(before.value);
    }
    if (after.present) {
      map['after'] = Variable<String>(after.value);
    }
    if (reason.present) {
      map['reason'] = Variable<String>(reason.value);
    }
    if (previous.present) {
      map['previous'] = Variable<String>(previous.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlanChangesCompanion(')
          ..write('childId: $childId, ')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('revision: $revision, ')
          ..write('deviceId: $deviceId, ')
          ..write('author: $author, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('planItemId: $planItemId, ')
          ..write('changedOn: $changedOn, ')
          ..write('type: $type, ')
          ..write('before: $before, ')
          ..write('after: $after, ')
          ..write('reason: $reason, ')
          ..write('previous: $previous, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $IntakesTable extends Intakes with TableInfo<$IntakesTable, Intake> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $IntakesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _childIdMeta = const VerificationMeta(
    'childId',
  );
  @override
  late final GeneratedColumn<String> childId = GeneratedColumn<String>(
    'child_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES children (id)',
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
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> createdAt =
      GeneratedColumn<int>(
        'created_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($IntakesTable.$convertercreatedAt);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> updatedAt =
      GeneratedColumn<int>(
        'updated_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($IntakesTable.$converterupdatedAt);
  static const VerificationMeta _revisionMeta = const VerificationMeta(
    'revision',
  );
  @override
  late final GeneratedColumn<int> revision = GeneratedColumn<int>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, int> deletedAt =
      GeneratedColumn<int>(
        'deleted_at',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($IntakesTable.$converterdeletedAtn);
  static const VerificationMeta _doseAmountMeta = const VerificationMeta(
    'doseAmount',
  );
  @override
  late final GeneratedColumn<String> doseAmount = GeneratedColumn<String>(
    'dose_amount',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DoseUnit?, String> doseUnit =
      GeneratedColumn<String>(
        'dose_unit',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<DoseUnit?>($IntakesTable.$converterdoseUnitn);
  static const VerificationMeta _doseConcentrationMeta = const VerificationMeta(
    'doseConcentration',
  );
  @override
  late final GeneratedColumn<String> doseConcentration =
      GeneratedColumn<String>(
        'dose_concentration',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _doseFlowMeta = const VerificationMeta(
    'doseFlow',
  );
  @override
  late final GeneratedColumn<String> doseFlow = GeneratedColumn<String>(
    'dose_flow',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _doseMinutesMeta = const VerificationMeta(
    'doseMinutes',
  );
  @override
  late final GeneratedColumn<String> doseMinutes = GeneratedColumn<String>(
    'dose_minutes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _doseDropsPerMlMeta = const VerificationMeta(
    'doseDropsPerMl',
  );
  @override
  late final GeneratedColumn<double> doseDropsPerMl = GeneratedColumn<double>(
    'dose_drops_per_ml',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _planItemIdMeta = const VerificationMeta(
    'planItemId',
  );
  @override
  late final GeneratedColumn<String> planItemId = GeneratedColumn<String>(
    'plan_item_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES plan_items (id)',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<Day, String> day =
      GeneratedColumn<String>(
        'day',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Day>($IntakesTable.$converterday);
  @override
  late final GeneratedColumnWithTypeConverter<ClockTime?, String> plannedTime =
      GeneratedColumn<String>(
        'planned_time',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<ClockTime?>($IntakesTable.$converterplannedTimen);
  @override
  late final GeneratedColumnWithTypeConverter<IntakeStatus, String> status =
      GeneratedColumn<String>(
        'status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<IntakeStatus>($IntakesTable.$converterstatus);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, int> takenAt =
      GeneratedColumn<int>(
        'taken_at',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($IntakesTable.$convertertakenAtn);
  static const VerificationMeta _takenAtOffsetMeta = const VerificationMeta(
    'takenAtOffset',
  );
  @override
  late final GeneratedColumn<int> takenAtOffset = GeneratedColumn<int>(
    'taken_at_offset',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _actualAmountMeta = const VerificationMeta(
    'actualAmount',
  );
  @override
  late final GeneratedColumn<String> actualAmount = GeneratedColumn<String>(
    'actual_amount',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _missedReasonMeta = const VerificationMeta(
    'missedReason',
  );
  @override
  late final GeneratedColumn<String> missedReason = GeneratedColumn<String>(
    'missed_reason',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _givenByMeta = const VerificationMeta(
    'givenBy',
  );
  @override
  late final GeneratedColumn<String> givenBy = GeneratedColumn<String>(
    'given_by',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    childId,
    id,
    createdAt,
    updatedAt,
    revision,
    deviceId,
    author,
    deletedAt,
    doseAmount,
    doseUnit,
    doseConcentration,
    doseFlow,
    doseMinutes,
    doseDropsPerMl,
    planItemId,
    day,
    plannedTime,
    status,
    takenAt,
    takenAtOffset,
    actualAmount,
    missedReason,
    givenBy,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'intakes';
  @override
  VerificationContext validateIntegrity(
    Insertable<Intake> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('child_id')) {
      context.handle(
        _childIdMeta,
        childId.isAcceptableOrUnknown(data['child_id']!, _childIdMeta),
      );
    } else if (isInserting) {
      context.missing(_childIdMeta);
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('revision')) {
      context.handle(
        _revisionMeta,
        revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta),
      );
    } else if (isInserting) {
      context.missing(_revisionMeta);
    }
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
    }
    if (data.containsKey('author')) {
      context.handle(
        _authorMeta,
        author.isAcceptableOrUnknown(data['author']!, _authorMeta),
      );
    }
    if (data.containsKey('dose_amount')) {
      context.handle(
        _doseAmountMeta,
        doseAmount.isAcceptableOrUnknown(data['dose_amount']!, _doseAmountMeta),
      );
    }
    if (data.containsKey('dose_concentration')) {
      context.handle(
        _doseConcentrationMeta,
        doseConcentration.isAcceptableOrUnknown(
          data['dose_concentration']!,
          _doseConcentrationMeta,
        ),
      );
    }
    if (data.containsKey('dose_flow')) {
      context.handle(
        _doseFlowMeta,
        doseFlow.isAcceptableOrUnknown(data['dose_flow']!, _doseFlowMeta),
      );
    }
    if (data.containsKey('dose_minutes')) {
      context.handle(
        _doseMinutesMeta,
        doseMinutes.isAcceptableOrUnknown(
          data['dose_minutes']!,
          _doseMinutesMeta,
        ),
      );
    }
    if (data.containsKey('dose_drops_per_ml')) {
      context.handle(
        _doseDropsPerMlMeta,
        doseDropsPerMl.isAcceptableOrUnknown(
          data['dose_drops_per_ml']!,
          _doseDropsPerMlMeta,
        ),
      );
    }
    if (data.containsKey('plan_item_id')) {
      context.handle(
        _planItemIdMeta,
        planItemId.isAcceptableOrUnknown(
          data['plan_item_id']!,
          _planItemIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_planItemIdMeta);
    }
    if (data.containsKey('taken_at_offset')) {
      context.handle(
        _takenAtOffsetMeta,
        takenAtOffset.isAcceptableOrUnknown(
          data['taken_at_offset']!,
          _takenAtOffsetMeta,
        ),
      );
    }
    if (data.containsKey('actual_amount')) {
      context.handle(
        _actualAmountMeta,
        actualAmount.isAcceptableOrUnknown(
          data['actual_amount']!,
          _actualAmountMeta,
        ),
      );
    }
    if (data.containsKey('missed_reason')) {
      context.handle(
        _missedReasonMeta,
        missedReason.isAcceptableOrUnknown(
          data['missed_reason']!,
          _missedReasonMeta,
        ),
      );
    }
    if (data.containsKey('given_by')) {
      context.handle(
        _givenByMeta,
        givenBy.isAcceptableOrUnknown(data['given_by']!, _givenByMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Intake map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Intake(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      childId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}child_id'],
      )!,
      createdAt: $IntakesTable.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}created_at'],
        )!,
      ),
      updatedAt: $IntakesTable.$converterupdatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}updated_at'],
        )!,
      ),
      revision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}revision'],
      )!,
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      )!,
      author: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author'],
      ),
      deletedAt: $IntakesTable.$converterdeletedAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}deleted_at'],
        ),
      ),
      planItemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}plan_item_id'],
      )!,
      day: $IntakesTable.$converterday.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}day'],
        )!,
      ),
      plannedTime: $IntakesTable.$converterplannedTimen.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}planned_time'],
        ),
      ),
      status: $IntakesTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        )!,
      ),
      takenAt: $IntakesTable.$convertertakenAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}taken_at'],
        ),
      ),
      takenAtOffset: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}taken_at_offset'],
      ),
      actualAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}actual_amount'],
      ),
      missedReason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}missed_reason'],
      ),
      givenBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}given_by'],
      ),
      doseAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dose_amount'],
      ),
      doseUnit: $IntakesTable.$converterdoseUnitn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}dose_unit'],
        ),
      ),
      doseConcentration: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dose_concentration'],
      ),
      doseFlow: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dose_flow'],
      ),
      doseMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dose_minutes'],
      ),
      doseDropsPerMl: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}dose_drops_per_ml'],
      ),
    );
  }

  @override
  $IntakesTable createAlias(String alias) {
    return $IntakesTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $convertercreatedAt =
      const UtcConverter();
  static TypeConverter<DateTime, int> $converterupdatedAt =
      const UtcConverter();
  static TypeConverter<DateTime, int> $converterdeletedAt =
      const UtcConverter();
  static TypeConverter<DateTime?, int?> $converterdeletedAtn =
      NullAwareTypeConverter.wrap($converterdeletedAt);
  static JsonTypeConverter2<DoseUnit, String, String> $converterdoseUnit =
      const EnumNameConverter<DoseUnit>(DoseUnit.values);
  static JsonTypeConverter2<DoseUnit?, String?, String?> $converterdoseUnitn =
      JsonTypeConverter2.asNullable($converterdoseUnit);
  static TypeConverter<Day, String> $converterday = const DayConverter();
  static TypeConverter<ClockTime, String> $converterplannedTime =
      const ClockTimeConverter();
  static TypeConverter<ClockTime?, String?> $converterplannedTimen =
      NullAwareTypeConverter.wrap($converterplannedTime);
  static JsonTypeConverter2<IntakeStatus, String, String> $converterstatus =
      const EnumNameConverter<IntakeStatus>(IntakeStatus.values);
  static TypeConverter<DateTime, int> $convertertakenAt = const UtcConverter();
  static TypeConverter<DateTime?, int?> $convertertakenAtn =
      NullAwareTypeConverter.wrap($convertertakenAt);
}

class IntakesCompanion extends UpdateCompanion<Intake> {
  final Value<String> childId;
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> revision;
  final Value<String> deviceId;
  final Value<String?> author;
  final Value<DateTime?> deletedAt;
  final Value<String?> doseAmount;
  final Value<DoseUnit?> doseUnit;
  final Value<String?> doseConcentration;
  final Value<String?> doseFlow;
  final Value<String?> doseMinutes;
  final Value<double?> doseDropsPerMl;
  final Value<String> planItemId;
  final Value<Day> day;
  final Value<ClockTime?> plannedTime;
  final Value<IntakeStatus> status;
  final Value<DateTime?> takenAt;
  final Value<int?> takenAtOffset;
  final Value<String?> actualAmount;
  final Value<String?> missedReason;
  final Value<String?> givenBy;
  final Value<int> rowid;
  const IntakesCompanion({
    this.childId = const Value.absent(),
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.revision = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.author = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.doseAmount = const Value.absent(),
    this.doseUnit = const Value.absent(),
    this.doseConcentration = const Value.absent(),
    this.doseFlow = const Value.absent(),
    this.doseMinutes = const Value.absent(),
    this.doseDropsPerMl = const Value.absent(),
    this.planItemId = const Value.absent(),
    this.day = const Value.absent(),
    this.plannedTime = const Value.absent(),
    this.status = const Value.absent(),
    this.takenAt = const Value.absent(),
    this.takenAtOffset = const Value.absent(),
    this.actualAmount = const Value.absent(),
    this.missedReason = const Value.absent(),
    this.givenBy = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  IntakesCompanion.insert({
    required String childId,
    required String id,
    required DateTime createdAt,
    required DateTime updatedAt,
    required int revision,
    required String deviceId,
    this.author = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.doseAmount = const Value.absent(),
    this.doseUnit = const Value.absent(),
    this.doseConcentration = const Value.absent(),
    this.doseFlow = const Value.absent(),
    this.doseMinutes = const Value.absent(),
    this.doseDropsPerMl = const Value.absent(),
    required String planItemId,
    required Day day,
    this.plannedTime = const Value.absent(),
    required IntakeStatus status,
    this.takenAt = const Value.absent(),
    this.takenAtOffset = const Value.absent(),
    this.actualAmount = const Value.absent(),
    this.missedReason = const Value.absent(),
    this.givenBy = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : childId = Value(childId),
       id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       revision = Value(revision),
       deviceId = Value(deviceId),
       planItemId = Value(planItemId),
       day = Value(day),
       status = Value(status);
  static Insertable<Intake> custom({
    Expression<String>? childId,
    Expression<String>? id,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? revision,
    Expression<String>? deviceId,
    Expression<String>? author,
    Expression<int>? deletedAt,
    Expression<String>? doseAmount,
    Expression<String>? doseUnit,
    Expression<String>? doseConcentration,
    Expression<String>? doseFlow,
    Expression<String>? doseMinutes,
    Expression<double>? doseDropsPerMl,
    Expression<String>? planItemId,
    Expression<String>? day,
    Expression<String>? plannedTime,
    Expression<String>? status,
    Expression<int>? takenAt,
    Expression<int>? takenAtOffset,
    Expression<String>? actualAmount,
    Expression<String>? missedReason,
    Expression<String>? givenBy,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (childId != null) 'child_id': childId,
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (revision != null) 'revision': revision,
      if (deviceId != null) 'device_id': deviceId,
      if (author != null) 'author': author,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (doseAmount != null) 'dose_amount': doseAmount,
      if (doseUnit != null) 'dose_unit': doseUnit,
      if (doseConcentration != null) 'dose_concentration': doseConcentration,
      if (doseFlow != null) 'dose_flow': doseFlow,
      if (doseMinutes != null) 'dose_minutes': doseMinutes,
      if (doseDropsPerMl != null) 'dose_drops_per_ml': doseDropsPerMl,
      if (planItemId != null) 'plan_item_id': planItemId,
      if (day != null) 'day': day,
      if (plannedTime != null) 'planned_time': plannedTime,
      if (status != null) 'status': status,
      if (takenAt != null) 'taken_at': takenAt,
      if (takenAtOffset != null) 'taken_at_offset': takenAtOffset,
      if (actualAmount != null) 'actual_amount': actualAmount,
      if (missedReason != null) 'missed_reason': missedReason,
      if (givenBy != null) 'given_by': givenBy,
      if (rowid != null) 'rowid': rowid,
    });
  }

  IntakesCompanion copyWith({
    Value<String>? childId,
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? revision,
    Value<String>? deviceId,
    Value<String?>? author,
    Value<DateTime?>? deletedAt,
    Value<String?>? doseAmount,
    Value<DoseUnit?>? doseUnit,
    Value<String?>? doseConcentration,
    Value<String?>? doseFlow,
    Value<String?>? doseMinutes,
    Value<double?>? doseDropsPerMl,
    Value<String>? planItemId,
    Value<Day>? day,
    Value<ClockTime?>? plannedTime,
    Value<IntakeStatus>? status,
    Value<DateTime?>? takenAt,
    Value<int?>? takenAtOffset,
    Value<String?>? actualAmount,
    Value<String?>? missedReason,
    Value<String?>? givenBy,
    Value<int>? rowid,
  }) {
    return IntakesCompanion(
      childId: childId ?? this.childId,
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      revision: revision ?? this.revision,
      deviceId: deviceId ?? this.deviceId,
      author: author ?? this.author,
      deletedAt: deletedAt ?? this.deletedAt,
      doseAmount: doseAmount ?? this.doseAmount,
      doseUnit: doseUnit ?? this.doseUnit,
      doseConcentration: doseConcentration ?? this.doseConcentration,
      doseFlow: doseFlow ?? this.doseFlow,
      doseMinutes: doseMinutes ?? this.doseMinutes,
      doseDropsPerMl: doseDropsPerMl ?? this.doseDropsPerMl,
      planItemId: planItemId ?? this.planItemId,
      day: day ?? this.day,
      plannedTime: plannedTime ?? this.plannedTime,
      status: status ?? this.status,
      takenAt: takenAt ?? this.takenAt,
      takenAtOffset: takenAtOffset ?? this.takenAtOffset,
      actualAmount: actualAmount ?? this.actualAmount,
      missedReason: missedReason ?? this.missedReason,
      givenBy: givenBy ?? this.givenBy,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (childId.present) {
      map['child_id'] = Variable<String>(childId.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(
        $IntakesTable.$convertercreatedAt.toSql(createdAt.value),
      );
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(
        $IntakesTable.$converterupdatedAt.toSql(updatedAt.value),
      );
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (author.present) {
      map['author'] = Variable<String>(author.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(
        $IntakesTable.$converterdeletedAtn.toSql(deletedAt.value),
      );
    }
    if (doseAmount.present) {
      map['dose_amount'] = Variable<String>(doseAmount.value);
    }
    if (doseUnit.present) {
      map['dose_unit'] = Variable<String>(
        $IntakesTable.$converterdoseUnitn.toSql(doseUnit.value),
      );
    }
    if (doseConcentration.present) {
      map['dose_concentration'] = Variable<String>(doseConcentration.value);
    }
    if (doseFlow.present) {
      map['dose_flow'] = Variable<String>(doseFlow.value);
    }
    if (doseMinutes.present) {
      map['dose_minutes'] = Variable<String>(doseMinutes.value);
    }
    if (doseDropsPerMl.present) {
      map['dose_drops_per_ml'] = Variable<double>(doseDropsPerMl.value);
    }
    if (planItemId.present) {
      map['plan_item_id'] = Variable<String>(planItemId.value);
    }
    if (day.present) {
      map['day'] = Variable<String>(
        $IntakesTable.$converterday.toSql(day.value),
      );
    }
    if (plannedTime.present) {
      map['planned_time'] = Variable<String>(
        $IntakesTable.$converterplannedTimen.toSql(plannedTime.value),
      );
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $IntakesTable.$converterstatus.toSql(status.value),
      );
    }
    if (takenAt.present) {
      map['taken_at'] = Variable<int>(
        $IntakesTable.$convertertakenAtn.toSql(takenAt.value),
      );
    }
    if (takenAtOffset.present) {
      map['taken_at_offset'] = Variable<int>(takenAtOffset.value);
    }
    if (actualAmount.present) {
      map['actual_amount'] = Variable<String>(actualAmount.value);
    }
    if (missedReason.present) {
      map['missed_reason'] = Variable<String>(missedReason.value);
    }
    if (givenBy.present) {
      map['given_by'] = Variable<String>(givenBy.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('IntakesCompanion(')
          ..write('childId: $childId, ')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('revision: $revision, ')
          ..write('deviceId: $deviceId, ')
          ..write('author: $author, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('doseAmount: $doseAmount, ')
          ..write('doseUnit: $doseUnit, ')
          ..write('doseConcentration: $doseConcentration, ')
          ..write('doseFlow: $doseFlow, ')
          ..write('doseMinutes: $doseMinutes, ')
          ..write('doseDropsPerMl: $doseDropsPerMl, ')
          ..write('planItemId: $planItemId, ')
          ..write('day: $day, ')
          ..write('plannedTime: $plannedTime, ')
          ..write('status: $status, ')
          ..write('takenAt: $takenAt, ')
          ..write('takenAtOffset: $takenAtOffset, ')
          ..write('actualAmount: $actualAmount, ')
          ..write('missedReason: $missedReason, ')
          ..write('givenBy: $givenBy, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ObservationsTable extends Observations
    with TableInfo<$ObservationsTable, Observation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ObservationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _childIdMeta = const VerificationMeta(
    'childId',
  );
  @override
  late final GeneratedColumn<String> childId = GeneratedColumn<String>(
    'child_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES children (id)',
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
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> createdAt =
      GeneratedColumn<int>(
        'created_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($ObservationsTable.$convertercreatedAt);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> updatedAt =
      GeneratedColumn<int>(
        'updated_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($ObservationsTable.$converterupdatedAt);
  static const VerificationMeta _revisionMeta = const VerificationMeta(
    'revision',
  );
  @override
  late final GeneratedColumn<int> revision = GeneratedColumn<int>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, int> deletedAt =
      GeneratedColumn<int>(
        'deleted_at',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($ObservationsTable.$converterdeletedAtn);
  static const VerificationMeta _episodeIdMeta = const VerificationMeta(
    'episodeId',
  );
  @override
  late final GeneratedColumn<String> episodeId = GeneratedColumn<String>(
    'episode_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES episodes (id)',
    ),
  );
  static const VerificationMeta _planItemIdMeta = const VerificationMeta(
    'planItemId',
  );
  @override
  late final GeneratedColumn<String> planItemId = GeneratedColumn<String>(
    'plan_item_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES plan_items (id)',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<Day, String> day =
      GeneratedColumn<String>(
        'day',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Day>($ObservationsTable.$converterday);
  @override
  late final GeneratedColumnWithTypeConverter<ClockTime?, String> time =
      GeneratedColumn<String>(
        'time',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<ClockTime?>($ObservationsTable.$convertertimen);
  @override
  late final GeneratedColumnWithTypeConverter<ObservationKind, String> kind =
      GeneratedColumn<String>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<ObservationKind>($ObservationsTable.$converterkind);
  static const VerificationMeta _numericValueMeta = const VerificationMeta(
    'numericValue',
  );
  @override
  late final GeneratedColumn<double> numericValue = GeneratedColumn<double>(
    'numeric_value',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<StateGrade?, String> grade =
      GeneratedColumn<String>(
        'grade',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<StateGrade?>($ObservationsTable.$convertergraden);
  @override
  late final GeneratedColumnWithTypeConverter<Day?, String> endedOn =
      GeneratedColumn<String>(
        'ended_on',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<Day?>($ObservationsTable.$converterendedOnn);
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Answer?, String> anaesthesia =
      GeneratedColumn<String>(
        'anaesthesia',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<Answer?>($ObservationsTable.$converteranaesthesian);
  @override
  late final GeneratedColumnWithTypeConverter<Answer?, String>
  hadComplications = GeneratedColumn<String>(
    'had_complications',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<Answer?>($ObservationsTable.$converterhadComplicationsn);
  static const VerificationMeta _complicationsMeta = const VerificationMeta(
    'complications',
  );
  @override
  late final GeneratedColumn<String> complications = GeneratedColumn<String>(
    'complications',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    childId,
    id,
    createdAt,
    updatedAt,
    revision,
    deviceId,
    author,
    deletedAt,
    episodeId,
    planItemId,
    day,
    time,
    kind,
    numericValue,
    grade,
    endedOn,
    description,
    anaesthesia,
    hadComplications,
    complications,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'observations';
  @override
  VerificationContext validateIntegrity(
    Insertable<Observation> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('child_id')) {
      context.handle(
        _childIdMeta,
        childId.isAcceptableOrUnknown(data['child_id']!, _childIdMeta),
      );
    } else if (isInserting) {
      context.missing(_childIdMeta);
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('revision')) {
      context.handle(
        _revisionMeta,
        revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta),
      );
    } else if (isInserting) {
      context.missing(_revisionMeta);
    }
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
    }
    if (data.containsKey('author')) {
      context.handle(
        _authorMeta,
        author.isAcceptableOrUnknown(data['author']!, _authorMeta),
      );
    }
    if (data.containsKey('episode_id')) {
      context.handle(
        _episodeIdMeta,
        episodeId.isAcceptableOrUnknown(data['episode_id']!, _episodeIdMeta),
      );
    }
    if (data.containsKey('plan_item_id')) {
      context.handle(
        _planItemIdMeta,
        planItemId.isAcceptableOrUnknown(
          data['plan_item_id']!,
          _planItemIdMeta,
        ),
      );
    }
    if (data.containsKey('numeric_value')) {
      context.handle(
        _numericValueMeta,
        numericValue.isAcceptableOrUnknown(
          data['numeric_value']!,
          _numericValueMeta,
        ),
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
    if (data.containsKey('complications')) {
      context.handle(
        _complicationsMeta,
        complications.isAcceptableOrUnknown(
          data['complications']!,
          _complicationsMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Observation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Observation(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      childId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}child_id'],
      )!,
      createdAt: $ObservationsTable.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}created_at'],
        )!,
      ),
      updatedAt: $ObservationsTable.$converterupdatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}updated_at'],
        )!,
      ),
      revision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}revision'],
      )!,
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      )!,
      author: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author'],
      ),
      deletedAt: $ObservationsTable.$converterdeletedAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}deleted_at'],
        ),
      ),
      episodeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}episode_id'],
      ),
      planItemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}plan_item_id'],
      ),
      day: $ObservationsTable.$converterday.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}day'],
        )!,
      ),
      time: $ObservationsTable.$convertertimen.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}time'],
        ),
      ),
      kind: $ObservationsTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kind'],
        )!,
      ),
      numericValue: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}numeric_value'],
      ),
      grade: $ObservationsTable.$convertergraden.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}grade'],
        ),
      ),
      endedOn: $ObservationsTable.$converterendedOnn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}ended_on'],
        ),
      ),
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      anaesthesia: $ObservationsTable.$converteranaesthesian.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}anaesthesia'],
        ),
      ),
      hadComplications: $ObservationsTable.$converterhadComplicationsn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}had_complications'],
        ),
      ),
      complications: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}complications'],
      ),
    );
  }

  @override
  $ObservationsTable createAlias(String alias) {
    return $ObservationsTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $convertercreatedAt =
      const UtcConverter();
  static TypeConverter<DateTime, int> $converterupdatedAt =
      const UtcConverter();
  static TypeConverter<DateTime, int> $converterdeletedAt =
      const UtcConverter();
  static TypeConverter<DateTime?, int?> $converterdeletedAtn =
      NullAwareTypeConverter.wrap($converterdeletedAt);
  static TypeConverter<Day, String> $converterday = const DayConverter();
  static TypeConverter<ClockTime, String> $convertertime =
      const ClockTimeConverter();
  static TypeConverter<ClockTime?, String?> $convertertimen =
      NullAwareTypeConverter.wrap($convertertime);
  static JsonTypeConverter2<ObservationKind, String, String> $converterkind =
      const EnumNameConverter<ObservationKind>(ObservationKind.values);
  static JsonTypeConverter2<StateGrade, String, String> $convertergrade =
      const EnumNameConverter<StateGrade>(StateGrade.values);
  static JsonTypeConverter2<StateGrade?, String?, String?> $convertergraden =
      JsonTypeConverter2.asNullable($convertergrade);
  static TypeConverter<Day, String> $converterendedOn = const DayConverter();
  static TypeConverter<Day?, String?> $converterendedOnn =
      NullAwareTypeConverter.wrap($converterendedOn);
  static JsonTypeConverter2<Answer, String, String> $converteranaesthesia =
      const EnumNameConverter<Answer>(Answer.values);
  static JsonTypeConverter2<Answer?, String?, String?> $converteranaesthesian =
      JsonTypeConverter2.asNullable($converteranaesthesia);
  static JsonTypeConverter2<Answer, String, String> $converterhadComplications =
      const EnumNameConverter<Answer>(Answer.values);
  static JsonTypeConverter2<Answer?, String?, String?>
  $converterhadComplicationsn = JsonTypeConverter2.asNullable(
    $converterhadComplications,
  );
}

class ObservationsCompanion extends UpdateCompanion<Observation> {
  final Value<String> childId;
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> revision;
  final Value<String> deviceId;
  final Value<String?> author;
  final Value<DateTime?> deletedAt;
  final Value<String?> episodeId;
  final Value<String?> planItemId;
  final Value<Day> day;
  final Value<ClockTime?> time;
  final Value<ObservationKind> kind;
  final Value<double?> numericValue;
  final Value<StateGrade?> grade;
  final Value<Day?> endedOn;
  final Value<String?> description;
  final Value<Answer?> anaesthesia;
  final Value<Answer?> hadComplications;
  final Value<String?> complications;
  final Value<int> rowid;
  const ObservationsCompanion({
    this.childId = const Value.absent(),
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.revision = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.author = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.episodeId = const Value.absent(),
    this.planItemId = const Value.absent(),
    this.day = const Value.absent(),
    this.time = const Value.absent(),
    this.kind = const Value.absent(),
    this.numericValue = const Value.absent(),
    this.grade = const Value.absent(),
    this.endedOn = const Value.absent(),
    this.description = const Value.absent(),
    this.anaesthesia = const Value.absent(),
    this.hadComplications = const Value.absent(),
    this.complications = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ObservationsCompanion.insert({
    required String childId,
    required String id,
    required DateTime createdAt,
    required DateTime updatedAt,
    required int revision,
    required String deviceId,
    this.author = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.episodeId = const Value.absent(),
    this.planItemId = const Value.absent(),
    required Day day,
    this.time = const Value.absent(),
    required ObservationKind kind,
    this.numericValue = const Value.absent(),
    this.grade = const Value.absent(),
    this.endedOn = const Value.absent(),
    this.description = const Value.absent(),
    this.anaesthesia = const Value.absent(),
    this.hadComplications = const Value.absent(),
    this.complications = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : childId = Value(childId),
       id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       revision = Value(revision),
       deviceId = Value(deviceId),
       day = Value(day),
       kind = Value(kind);
  static Insertable<Observation> custom({
    Expression<String>? childId,
    Expression<String>? id,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? revision,
    Expression<String>? deviceId,
    Expression<String>? author,
    Expression<int>? deletedAt,
    Expression<String>? episodeId,
    Expression<String>? planItemId,
    Expression<String>? day,
    Expression<String>? time,
    Expression<String>? kind,
    Expression<double>? numericValue,
    Expression<String>? grade,
    Expression<String>? endedOn,
    Expression<String>? description,
    Expression<String>? anaesthesia,
    Expression<String>? hadComplications,
    Expression<String>? complications,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (childId != null) 'child_id': childId,
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (revision != null) 'revision': revision,
      if (deviceId != null) 'device_id': deviceId,
      if (author != null) 'author': author,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (episodeId != null) 'episode_id': episodeId,
      if (planItemId != null) 'plan_item_id': planItemId,
      if (day != null) 'day': day,
      if (time != null) 'time': time,
      if (kind != null) 'kind': kind,
      if (numericValue != null) 'numeric_value': numericValue,
      if (grade != null) 'grade': grade,
      if (endedOn != null) 'ended_on': endedOn,
      if (description != null) 'description': description,
      if (anaesthesia != null) 'anaesthesia': anaesthesia,
      if (hadComplications != null) 'had_complications': hadComplications,
      if (complications != null) 'complications': complications,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ObservationsCompanion copyWith({
    Value<String>? childId,
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? revision,
    Value<String>? deviceId,
    Value<String?>? author,
    Value<DateTime?>? deletedAt,
    Value<String?>? episodeId,
    Value<String?>? planItemId,
    Value<Day>? day,
    Value<ClockTime?>? time,
    Value<ObservationKind>? kind,
    Value<double?>? numericValue,
    Value<StateGrade?>? grade,
    Value<Day?>? endedOn,
    Value<String?>? description,
    Value<Answer?>? anaesthesia,
    Value<Answer?>? hadComplications,
    Value<String?>? complications,
    Value<int>? rowid,
  }) {
    return ObservationsCompanion(
      childId: childId ?? this.childId,
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      revision: revision ?? this.revision,
      deviceId: deviceId ?? this.deviceId,
      author: author ?? this.author,
      deletedAt: deletedAt ?? this.deletedAt,
      episodeId: episodeId ?? this.episodeId,
      planItemId: planItemId ?? this.planItemId,
      day: day ?? this.day,
      time: time ?? this.time,
      kind: kind ?? this.kind,
      numericValue: numericValue ?? this.numericValue,
      grade: grade ?? this.grade,
      endedOn: endedOn ?? this.endedOn,
      description: description ?? this.description,
      anaesthesia: anaesthesia ?? this.anaesthesia,
      hadComplications: hadComplications ?? this.hadComplications,
      complications: complications ?? this.complications,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (childId.present) {
      map['child_id'] = Variable<String>(childId.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(
        $ObservationsTable.$convertercreatedAt.toSql(createdAt.value),
      );
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(
        $ObservationsTable.$converterupdatedAt.toSql(updatedAt.value),
      );
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (author.present) {
      map['author'] = Variable<String>(author.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(
        $ObservationsTable.$converterdeletedAtn.toSql(deletedAt.value),
      );
    }
    if (episodeId.present) {
      map['episode_id'] = Variable<String>(episodeId.value);
    }
    if (planItemId.present) {
      map['plan_item_id'] = Variable<String>(planItemId.value);
    }
    if (day.present) {
      map['day'] = Variable<String>(
        $ObservationsTable.$converterday.toSql(day.value),
      );
    }
    if (time.present) {
      map['time'] = Variable<String>(
        $ObservationsTable.$convertertimen.toSql(time.value),
      );
    }
    if (kind.present) {
      map['kind'] = Variable<String>(
        $ObservationsTable.$converterkind.toSql(kind.value),
      );
    }
    if (numericValue.present) {
      map['numeric_value'] = Variable<double>(numericValue.value);
    }
    if (grade.present) {
      map['grade'] = Variable<String>(
        $ObservationsTable.$convertergraden.toSql(grade.value),
      );
    }
    if (endedOn.present) {
      map['ended_on'] = Variable<String>(
        $ObservationsTable.$converterendedOnn.toSql(endedOn.value),
      );
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (anaesthesia.present) {
      map['anaesthesia'] = Variable<String>(
        $ObservationsTable.$converteranaesthesian.toSql(anaesthesia.value),
      );
    }
    if (hadComplications.present) {
      map['had_complications'] = Variable<String>(
        $ObservationsTable.$converterhadComplicationsn.toSql(
          hadComplications.value,
        ),
      );
    }
    if (complications.present) {
      map['complications'] = Variable<String>(complications.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ObservationsCompanion(')
          ..write('childId: $childId, ')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('revision: $revision, ')
          ..write('deviceId: $deviceId, ')
          ..write('author: $author, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('episodeId: $episodeId, ')
          ..write('planItemId: $planItemId, ')
          ..write('day: $day, ')
          ..write('time: $time, ')
          ..write('kind: $kind, ')
          ..write('numericValue: $numericValue, ')
          ..write('grade: $grade, ')
          ..write('endedOn: $endedOn, ')
          ..write('description: $description, ')
          ..write('anaesthesia: $anaesthesia, ')
          ..write('hadComplications: $hadComplications, ')
          ..write('complications: $complications, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AttachmentsTable extends Attachments
    with TableInfo<$AttachmentsTable, Attachment> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AttachmentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _childIdMeta = const VerificationMeta(
    'childId',
  );
  @override
  late final GeneratedColumn<String> childId = GeneratedColumn<String>(
    'child_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES children (id)',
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
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> createdAt =
      GeneratedColumn<int>(
        'created_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($AttachmentsTable.$convertercreatedAt);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> updatedAt =
      GeneratedColumn<int>(
        'updated_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($AttachmentsTable.$converterupdatedAt);
  static const VerificationMeta _revisionMeta = const VerificationMeta(
    'revision',
  );
  @override
  late final GeneratedColumn<int> revision = GeneratedColumn<int>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, int> deletedAt =
      GeneratedColumn<int>(
        'deleted_at',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($AttachmentsTable.$converterdeletedAtn);
  static const VerificationMeta _episodeIdMeta = const VerificationMeta(
    'episodeId',
  );
  @override
  late final GeneratedColumn<String> episodeId = GeneratedColumn<String>(
    'episode_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES episodes (id)',
    ),
  );
  static const VerificationMeta _planItemIdMeta = const VerificationMeta(
    'planItemId',
  );
  @override
  late final GeneratedColumn<String> planItemId = GeneratedColumn<String>(
    'plan_item_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES plan_items (id)',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<AttachmentKind, String> kind =
      GeneratedColumn<String>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<AttachmentKind>($AttachmentsTable.$converterkind);
  static const VerificationMeta _fileNameMeta = const VerificationMeta(
    'fileName',
  );
  @override
  late final GeneratedColumn<String> fileName = GeneratedColumn<String>(
    'file_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _byteSizeMeta = const VerificationMeta(
    'byteSize',
  );
  @override
  late final GeneratedColumn<int> byteSize = GeneratedColumn<int>(
    'byte_size',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _durationSecondsMeta = const VerificationMeta(
    'durationSeconds',
  );
  @override
  late final GeneratedColumn<int> durationSeconds = GeneratedColumn<int>(
    'duration_seconds',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> takenAt =
      GeneratedColumn<int>(
        'taken_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($AttachmentsTable.$convertertakenAt);
  static const VerificationMeta _takenAtOffsetMeta = const VerificationMeta(
    'takenAtOffset',
  );
  @override
  late final GeneratedColumn<int> takenAtOffset = GeneratedColumn<int>(
    'taken_at_offset',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    childId,
    id,
    createdAt,
    updatedAt,
    revision,
    deviceId,
    author,
    deletedAt,
    episodeId,
    planItemId,
    kind,
    fileName,
    byteSize,
    durationSeconds,
    takenAt,
    takenAtOffset,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'attachments';
  @override
  VerificationContext validateIntegrity(
    Insertable<Attachment> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('child_id')) {
      context.handle(
        _childIdMeta,
        childId.isAcceptableOrUnknown(data['child_id']!, _childIdMeta),
      );
    } else if (isInserting) {
      context.missing(_childIdMeta);
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('revision')) {
      context.handle(
        _revisionMeta,
        revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta),
      );
    } else if (isInserting) {
      context.missing(_revisionMeta);
    }
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
    }
    if (data.containsKey('author')) {
      context.handle(
        _authorMeta,
        author.isAcceptableOrUnknown(data['author']!, _authorMeta),
      );
    }
    if (data.containsKey('episode_id')) {
      context.handle(
        _episodeIdMeta,
        episodeId.isAcceptableOrUnknown(data['episode_id']!, _episodeIdMeta),
      );
    }
    if (data.containsKey('plan_item_id')) {
      context.handle(
        _planItemIdMeta,
        planItemId.isAcceptableOrUnknown(
          data['plan_item_id']!,
          _planItemIdMeta,
        ),
      );
    }
    if (data.containsKey('file_name')) {
      context.handle(
        _fileNameMeta,
        fileName.isAcceptableOrUnknown(data['file_name']!, _fileNameMeta),
      );
    } else if (isInserting) {
      context.missing(_fileNameMeta);
    }
    if (data.containsKey('byte_size')) {
      context.handle(
        _byteSizeMeta,
        byteSize.isAcceptableOrUnknown(data['byte_size']!, _byteSizeMeta),
      );
    } else if (isInserting) {
      context.missing(_byteSizeMeta);
    }
    if (data.containsKey('duration_seconds')) {
      context.handle(
        _durationSecondsMeta,
        durationSeconds.isAcceptableOrUnknown(
          data['duration_seconds']!,
          _durationSecondsMeta,
        ),
      );
    }
    if (data.containsKey('taken_at_offset')) {
      context.handle(
        _takenAtOffsetMeta,
        takenAtOffset.isAcceptableOrUnknown(
          data['taken_at_offset']!,
          _takenAtOffsetMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_takenAtOffsetMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Attachment map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Attachment(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      childId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}child_id'],
      )!,
      createdAt: $AttachmentsTable.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}created_at'],
        )!,
      ),
      updatedAt: $AttachmentsTable.$converterupdatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}updated_at'],
        )!,
      ),
      revision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}revision'],
      )!,
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      )!,
      author: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author'],
      ),
      deletedAt: $AttachmentsTable.$converterdeletedAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}deleted_at'],
        ),
      ),
      episodeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}episode_id'],
      ),
      planItemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}plan_item_id'],
      ),
      kind: $AttachmentsTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kind'],
        )!,
      ),
      fileName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_name'],
      )!,
      byteSize: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}byte_size'],
      )!,
      durationSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_seconds'],
      ),
      takenAt: $AttachmentsTable.$convertertakenAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}taken_at'],
        )!,
      ),
      takenAtOffset: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}taken_at_offset'],
      )!,
    );
  }

  @override
  $AttachmentsTable createAlias(String alias) {
    return $AttachmentsTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $convertercreatedAt =
      const UtcConverter();
  static TypeConverter<DateTime, int> $converterupdatedAt =
      const UtcConverter();
  static TypeConverter<DateTime, int> $converterdeletedAt =
      const UtcConverter();
  static TypeConverter<DateTime?, int?> $converterdeletedAtn =
      NullAwareTypeConverter.wrap($converterdeletedAt);
  static JsonTypeConverter2<AttachmentKind, String, String> $converterkind =
      const EnumNameConverter<AttachmentKind>(AttachmentKind.values);
  static TypeConverter<DateTime, int> $convertertakenAt = const UtcConverter();
}

class AttachmentsCompanion extends UpdateCompanion<Attachment> {
  final Value<String> childId;
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> revision;
  final Value<String> deviceId;
  final Value<String?> author;
  final Value<DateTime?> deletedAt;
  final Value<String?> episodeId;
  final Value<String?> planItemId;
  final Value<AttachmentKind> kind;
  final Value<String> fileName;
  final Value<int> byteSize;
  final Value<int?> durationSeconds;
  final Value<DateTime> takenAt;
  final Value<int> takenAtOffset;
  final Value<int> rowid;
  const AttachmentsCompanion({
    this.childId = const Value.absent(),
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.revision = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.author = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.episodeId = const Value.absent(),
    this.planItemId = const Value.absent(),
    this.kind = const Value.absent(),
    this.fileName = const Value.absent(),
    this.byteSize = const Value.absent(),
    this.durationSeconds = const Value.absent(),
    this.takenAt = const Value.absent(),
    this.takenAtOffset = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AttachmentsCompanion.insert({
    required String childId,
    required String id,
    required DateTime createdAt,
    required DateTime updatedAt,
    required int revision,
    required String deviceId,
    this.author = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.episodeId = const Value.absent(),
    this.planItemId = const Value.absent(),
    required AttachmentKind kind,
    required String fileName,
    required int byteSize,
    this.durationSeconds = const Value.absent(),
    required DateTime takenAt,
    required int takenAtOffset,
    this.rowid = const Value.absent(),
  }) : childId = Value(childId),
       id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       revision = Value(revision),
       deviceId = Value(deviceId),
       kind = Value(kind),
       fileName = Value(fileName),
       byteSize = Value(byteSize),
       takenAt = Value(takenAt),
       takenAtOffset = Value(takenAtOffset);
  static Insertable<Attachment> custom({
    Expression<String>? childId,
    Expression<String>? id,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? revision,
    Expression<String>? deviceId,
    Expression<String>? author,
    Expression<int>? deletedAt,
    Expression<String>? episodeId,
    Expression<String>? planItemId,
    Expression<String>? kind,
    Expression<String>? fileName,
    Expression<int>? byteSize,
    Expression<int>? durationSeconds,
    Expression<int>? takenAt,
    Expression<int>? takenAtOffset,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (childId != null) 'child_id': childId,
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (revision != null) 'revision': revision,
      if (deviceId != null) 'device_id': deviceId,
      if (author != null) 'author': author,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (episodeId != null) 'episode_id': episodeId,
      if (planItemId != null) 'plan_item_id': planItemId,
      if (kind != null) 'kind': kind,
      if (fileName != null) 'file_name': fileName,
      if (byteSize != null) 'byte_size': byteSize,
      if (durationSeconds != null) 'duration_seconds': durationSeconds,
      if (takenAt != null) 'taken_at': takenAt,
      if (takenAtOffset != null) 'taken_at_offset': takenAtOffset,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AttachmentsCompanion copyWith({
    Value<String>? childId,
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? revision,
    Value<String>? deviceId,
    Value<String?>? author,
    Value<DateTime?>? deletedAt,
    Value<String?>? episodeId,
    Value<String?>? planItemId,
    Value<AttachmentKind>? kind,
    Value<String>? fileName,
    Value<int>? byteSize,
    Value<int?>? durationSeconds,
    Value<DateTime>? takenAt,
    Value<int>? takenAtOffset,
    Value<int>? rowid,
  }) {
    return AttachmentsCompanion(
      childId: childId ?? this.childId,
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      revision: revision ?? this.revision,
      deviceId: deviceId ?? this.deviceId,
      author: author ?? this.author,
      deletedAt: deletedAt ?? this.deletedAt,
      episodeId: episodeId ?? this.episodeId,
      planItemId: planItemId ?? this.planItemId,
      kind: kind ?? this.kind,
      fileName: fileName ?? this.fileName,
      byteSize: byteSize ?? this.byteSize,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      takenAt: takenAt ?? this.takenAt,
      takenAtOffset: takenAtOffset ?? this.takenAtOffset,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (childId.present) {
      map['child_id'] = Variable<String>(childId.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(
        $AttachmentsTable.$convertercreatedAt.toSql(createdAt.value),
      );
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(
        $AttachmentsTable.$converterupdatedAt.toSql(updatedAt.value),
      );
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (author.present) {
      map['author'] = Variable<String>(author.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(
        $AttachmentsTable.$converterdeletedAtn.toSql(deletedAt.value),
      );
    }
    if (episodeId.present) {
      map['episode_id'] = Variable<String>(episodeId.value);
    }
    if (planItemId.present) {
      map['plan_item_id'] = Variable<String>(planItemId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(
        $AttachmentsTable.$converterkind.toSql(kind.value),
      );
    }
    if (fileName.present) {
      map['file_name'] = Variable<String>(fileName.value);
    }
    if (byteSize.present) {
      map['byte_size'] = Variable<int>(byteSize.value);
    }
    if (durationSeconds.present) {
      map['duration_seconds'] = Variable<int>(durationSeconds.value);
    }
    if (takenAt.present) {
      map['taken_at'] = Variable<int>(
        $AttachmentsTable.$convertertakenAt.toSql(takenAt.value),
      );
    }
    if (takenAtOffset.present) {
      map['taken_at_offset'] = Variable<int>(takenAtOffset.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AttachmentsCompanion(')
          ..write('childId: $childId, ')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('revision: $revision, ')
          ..write('deviceId: $deviceId, ')
          ..write('author: $author, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('episodeId: $episodeId, ')
          ..write('planItemId: $planItemId, ')
          ..write('kind: $kind, ')
          ..write('fileName: $fileName, ')
          ..write('byteSize: $byteSize, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('takenAt: $takenAt, ')
          ..write('takenAtOffset: $takenAtOffset, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RecordChangesTable extends RecordChanges
    with TableInfo<$RecordChangesTable, RecordChange> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecordChangesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _childIdMeta = const VerificationMeta(
    'childId',
  );
  @override
  late final GeneratedColumn<String> childId = GeneratedColumn<String>(
    'child_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES children (id)',
    ),
  );
  static const VerificationMeta _changedTableMeta = const VerificationMeta(
    'changedTable',
  );
  @override
  late final GeneratedColumn<String> changedTable = GeneratedColumn<String>(
    'changed_table',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recordIdMeta = const VerificationMeta(
    'recordId',
  );
  @override
  late final GeneratedColumn<String> recordId = GeneratedColumn<String>(
    'record_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> changedAt =
      GeneratedColumn<int>(
        'changed_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($RecordChangesTable.$converterchangedAt);
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  @override
  late final GeneratedColumnWithTypeConverter<Map<String, Object?>, String>
  before = GeneratedColumn<String>(
    'before',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<Map<String, Object?>>($RecordChangesTable.$converterbefore);
  static const VerificationMeta _fromImportMeta = const VerificationMeta(
    'fromImport',
  );
  @override
  late final GeneratedColumn<bool> fromImport = GeneratedColumn<bool>(
    'from_import',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("from_import" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    childId,
    changedTable,
    recordId,
    changedAt,
    deviceId,
    author,
    before,
    fromImport,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'record_changes';
  @override
  VerificationContext validateIntegrity(
    Insertable<RecordChange> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('child_id')) {
      context.handle(
        _childIdMeta,
        childId.isAcceptableOrUnknown(data['child_id']!, _childIdMeta),
      );
    } else if (isInserting) {
      context.missing(_childIdMeta);
    }
    if (data.containsKey('changed_table')) {
      context.handle(
        _changedTableMeta,
        changedTable.isAcceptableOrUnknown(
          data['changed_table']!,
          _changedTableMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_changedTableMeta);
    }
    if (data.containsKey('record_id')) {
      context.handle(
        _recordIdMeta,
        recordId.isAcceptableOrUnknown(data['record_id']!, _recordIdMeta),
      );
    } else if (isInserting) {
      context.missing(_recordIdMeta);
    }
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
    }
    if (data.containsKey('author')) {
      context.handle(
        _authorMeta,
        author.isAcceptableOrUnknown(data['author']!, _authorMeta),
      );
    }
    if (data.containsKey('from_import')) {
      context.handle(
        _fromImportMeta,
        fromImport.isAcceptableOrUnknown(data['from_import']!, _fromImportMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RecordChange map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RecordChange(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      childId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}child_id'],
      )!,
      changedTable: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}changed_table'],
      )!,
      recordId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}record_id'],
      )!,
      changedAt: $RecordChangesTable.$converterchangedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}changed_at'],
        )!,
      ),
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      )!,
      author: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author'],
      ),
      before: $RecordChangesTable.$converterbefore.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}before'],
        )!,
      ),
      fromImport: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}from_import'],
      )!,
    );
  }

  @override
  $RecordChangesTable createAlias(String alias) {
    return $RecordChangesTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $converterchangedAt =
      const UtcConverter();
  static TypeConverter<Map<String, Object?>, String> $converterbefore =
      const JsonMapConverter();
}

class RecordChangesCompanion extends UpdateCompanion<RecordChange> {
  final Value<String> id;
  final Value<String> childId;
  final Value<String> changedTable;
  final Value<String> recordId;
  final Value<DateTime> changedAt;
  final Value<String> deviceId;
  final Value<String?> author;
  final Value<Map<String, Object?>> before;
  final Value<bool> fromImport;
  final Value<int> rowid;
  const RecordChangesCompanion({
    this.id = const Value.absent(),
    this.childId = const Value.absent(),
    this.changedTable = const Value.absent(),
    this.recordId = const Value.absent(),
    this.changedAt = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.author = const Value.absent(),
    this.before = const Value.absent(),
    this.fromImport = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RecordChangesCompanion.insert({
    required String id,
    required String childId,
    required String changedTable,
    required String recordId,
    required DateTime changedAt,
    required String deviceId,
    this.author = const Value.absent(),
    required Map<String, Object?> before,
    this.fromImport = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       childId = Value(childId),
       changedTable = Value(changedTable),
       recordId = Value(recordId),
       changedAt = Value(changedAt),
       deviceId = Value(deviceId),
       before = Value(before);
  static Insertable<RecordChange> custom({
    Expression<String>? id,
    Expression<String>? childId,
    Expression<String>? changedTable,
    Expression<String>? recordId,
    Expression<int>? changedAt,
    Expression<String>? deviceId,
    Expression<String>? author,
    Expression<String>? before,
    Expression<bool>? fromImport,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (childId != null) 'child_id': childId,
      if (changedTable != null) 'changed_table': changedTable,
      if (recordId != null) 'record_id': recordId,
      if (changedAt != null) 'changed_at': changedAt,
      if (deviceId != null) 'device_id': deviceId,
      if (author != null) 'author': author,
      if (before != null) 'before': before,
      if (fromImport != null) 'from_import': fromImport,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RecordChangesCompanion copyWith({
    Value<String>? id,
    Value<String>? childId,
    Value<String>? changedTable,
    Value<String>? recordId,
    Value<DateTime>? changedAt,
    Value<String>? deviceId,
    Value<String?>? author,
    Value<Map<String, Object?>>? before,
    Value<bool>? fromImport,
    Value<int>? rowid,
  }) {
    return RecordChangesCompanion(
      id: id ?? this.id,
      childId: childId ?? this.childId,
      changedTable: changedTable ?? this.changedTable,
      recordId: recordId ?? this.recordId,
      changedAt: changedAt ?? this.changedAt,
      deviceId: deviceId ?? this.deviceId,
      author: author ?? this.author,
      before: before ?? this.before,
      fromImport: fromImport ?? this.fromImport,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (childId.present) {
      map['child_id'] = Variable<String>(childId.value);
    }
    if (changedTable.present) {
      map['changed_table'] = Variable<String>(changedTable.value);
    }
    if (recordId.present) {
      map['record_id'] = Variable<String>(recordId.value);
    }
    if (changedAt.present) {
      map['changed_at'] = Variable<int>(
        $RecordChangesTable.$converterchangedAt.toSql(changedAt.value),
      );
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (author.present) {
      map['author'] = Variable<String>(author.value);
    }
    if (before.present) {
      map['before'] = Variable<String>(
        $RecordChangesTable.$converterbefore.toSql(before.value),
      );
    }
    if (fromImport.present) {
      map['from_import'] = Variable<bool>(fromImport.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecordChangesCompanion(')
          ..write('id: $id, ')
          ..write('childId: $childId, ')
          ..write('changedTable: $changedTable, ')
          ..write('recordId: $recordId, ')
          ..write('changedAt: $changedAt, ')
          ..write('deviceId: $deviceId, ')
          ..write('author: $author, ')
          ..write('before: $before, ')
          ..write('fromImport: $fromImport, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DeletedChildrenTable extends DeletedChildren
    with TableInfo<$DeletedChildrenTable, DeletedChild> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DeletedChildrenTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> deletedAt =
      GeneratedColumn<int>(
        'deleted_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($DeletedChildrenTable.$converterdeletedAt);
  @override
  List<GeneratedColumn> get $columns => [id, deletedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'deleted_children';
  @override
  VerificationContext validateIntegrity(
    Insertable<DeletedChild> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DeletedChild map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DeletedChild(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      deletedAt: $DeletedChildrenTable.$converterdeletedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}deleted_at'],
        )!,
      ),
    );
  }

  @override
  $DeletedChildrenTable createAlias(String alias) {
    return $DeletedChildrenTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $converterdeletedAt =
      const UtcConverter();
}

class DeletedChild extends DataClass implements Insertable<DeletedChild> {
  final String id;
  final DateTime deletedAt;
  const DeletedChild({required this.id, required this.deletedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    {
      map['deleted_at'] = Variable<int>(
        $DeletedChildrenTable.$converterdeletedAt.toSql(deletedAt),
      );
    }
    return map;
  }

  DeletedChildrenCompanion toCompanion(bool nullToAbsent) {
    return DeletedChildrenCompanion(id: Value(id), deletedAt: Value(deletedAt));
  }

  factory DeletedChild.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DeletedChild(
      id: serializer.fromJson<String>(json['id']),
      deletedAt: serializer.fromJson<DateTime>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'deletedAt': serializer.toJson<DateTime>(deletedAt),
    };
  }

  DeletedChild copyWith({String? id, DateTime? deletedAt}) =>
      DeletedChild(id: id ?? this.id, deletedAt: deletedAt ?? this.deletedAt);
  DeletedChild copyWithCompanion(DeletedChildrenCompanion data) {
    return DeletedChild(
      id: data.id.present ? data.id.value : this.id,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DeletedChild(')
          ..write('id: $id, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, deletedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DeletedChild &&
          other.id == this.id &&
          other.deletedAt == this.deletedAt);
}

class DeletedChildrenCompanion extends UpdateCompanion<DeletedChild> {
  final Value<String> id;
  final Value<DateTime> deletedAt;
  final Value<int> rowid;
  const DeletedChildrenCompanion({
    this.id = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DeletedChildrenCompanion.insert({
    required String id,
    required DateTime deletedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       deletedAt = Value(deletedAt);
  static Insertable<DeletedChild> custom({
    Expression<String>? id,
    Expression<int>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DeletedChildrenCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? deletedAt,
    Value<int>? rowid,
  }) {
    return DeletedChildrenCompanion(
      id: id ?? this.id,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(
        $DeletedChildrenTable.$converterdeletedAt.toSql(deletedAt.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DeletedChildrenCompanion(')
          ..write('id: $id, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalValuesTable extends LocalValues
    with TableInfo<$LocalValuesTable, LocalValue> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalValuesTable(this.attachedDatabase, [this._alias]);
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
  static const String $name = 'local_values';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalValue> instance, {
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
  LocalValue map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalValue(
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
  $LocalValuesTable createAlias(String alias) {
    return $LocalValuesTable(attachedDatabase, alias);
  }
}

class LocalValue extends DataClass implements Insertable<LocalValue> {
  final String key;
  final String value;
  const LocalValue({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  LocalValuesCompanion toCompanion(bool nullToAbsent) {
    return LocalValuesCompanion(key: Value(key), value: Value(value));
  }

  factory LocalValue.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalValue(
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

  LocalValue copyWith({String? key, String? value}) =>
      LocalValue(key: key ?? this.key, value: value ?? this.value);
  LocalValue copyWithCompanion(LocalValuesCompanion data) {
    return LocalValue(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalValue(')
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
      (other is LocalValue &&
          other.key == this.key &&
          other.value == this.value);
}

class LocalValuesCompanion extends UpdateCompanion<LocalValue> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const LocalValuesCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalValuesCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<LocalValue> custom({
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

  LocalValuesCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return LocalValuesCompanion(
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
    return (StringBuffer('LocalValuesCompanion(')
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
  late final $ChildrenTable children = $ChildrenTable(this);
  late final $EpisodesTable episodes = $EpisodesTable(this);
  late final $EpisodeEventsTable episodeEvents = $EpisodeEventsTable(this);
  late final $EpisodePartsTable episodeParts = $EpisodePartsTable(this);
  late final $PlanItemsTable planItems = $PlanItemsTable(this);
  late final $AidGivenTableTable aidGivenTable = $AidGivenTableTable(this);
  late final $DayEntriesTable dayEntries = $DayEntriesTable(this);
  late final $DayStatesTable dayStates = $DayStatesTable(this);
  late final $ExposuresTable exposures = $ExposuresTable(this);
  late final $PlanChangesTable planChanges = $PlanChangesTable(this);
  late final $IntakesTable intakes = $IntakesTable(this);
  late final $ObservationsTable observations = $ObservationsTable(this);
  late final $AttachmentsTable attachments = $AttachmentsTable(this);
  late final $RecordChangesTable recordChanges = $RecordChangesTable(this);
  late final $DeletedChildrenTable deletedChildren = $DeletedChildrenTable(
    this,
  );
  late final $LocalValuesTable localValues = $LocalValuesTable(this);
  late final Index episodesChildStart = Index(
    'episodes_child_start',
    'CREATE INDEX episodes_child_start ON episodes (child_id, started_at)',
  );
  late final Index episodeEventsEpisode = Index(
    'episode_events_episode',
    'CREATE INDEX episode_events_episode ON episode_events (episode_id, happened_at)',
  );
  late final Index episodeEventsChild = Index(
    'episode_events_child',
    'CREATE INDEX episode_events_child ON episode_events (child_id)',
  );
  late final Index episodePartsEpisode = Index(
    'episode_parts_episode',
    'CREATE INDEX episode_parts_episode ON episode_parts (episode_id)',
  );
  late final Index episodePartsChild = Index(
    'episode_parts_child',
    'CREATE INDEX episode_parts_child ON episode_parts (child_id)',
  );
  late final Index aidGivenEpisode = Index(
    'aid_given_episode',
    'CREATE INDEX aid_given_episode ON aid_given (episode_id)',
  );
  late final Index aidGivenChild = Index(
    'aid_given_child',
    'CREATE INDEX aid_given_child ON aid_given (child_id, given_at)',
  );
  late final Index dayEntriesChildDay = Index(
    'day_entries_child_day',
    'CREATE INDEX day_entries_child_day ON day_entries (child_id, day)',
  );
  late final Index dayStatesChildDay = Index(
    'day_states_child_day',
    'CREATE INDEX day_states_child_day ON day_states (child_id, day)',
  );
  late final Index exposuresChildDay = Index(
    'exposures_child_day',
    'CREATE INDEX exposures_child_day ON exposures (child_id, day)',
  );
  late final Index planItemsChild = Index(
    'plan_items_child',
    'CREATE INDEX plan_items_child ON plan_items (child_id)',
  );
  late final Index planChangesChild = Index(
    'plan_changes_child',
    'CREATE INDEX plan_changes_child ON plan_changes (child_id, changed_on)',
  );
  late final Index planChangesItem = Index(
    'plan_changes_item',
    'CREATE INDEX plan_changes_item ON plan_changes (plan_item_id)',
  );
  late final Index intakesChildDay = Index(
    'intakes_child_day',
    'CREATE INDEX intakes_child_day ON intakes (child_id, day)',
  );
  late final Index intakesItemDay = Index(
    'intakes_item_day',
    'CREATE INDEX intakes_item_day ON intakes (plan_item_id, day)',
  );
  late final Index observationsChildDay = Index(
    'observations_child_day',
    'CREATE INDEX observations_child_day ON observations (child_id, day)',
  );
  late final Index observationsEpisode = Index(
    'observations_episode',
    'CREATE INDEX observations_episode ON observations (episode_id)',
  );
  late final Index observationsItem = Index(
    'observations_item',
    'CREATE INDEX observations_item ON observations (plan_item_id)',
  );
  late final Index attachmentsChild = Index(
    'attachments_child',
    'CREATE INDEX attachments_child ON attachments (child_id, taken_at)',
  );
  late final Index attachmentsEpisode = Index(
    'attachments_episode',
    'CREATE INDEX attachments_episode ON attachments (episode_id)',
  );
  late final Index attachmentsItem = Index(
    'attachments_item',
    'CREATE INDEX attachments_item ON attachments (plan_item_id)',
  );
  late final Index recordChangesRecord = Index(
    'record_changes_record',
    'CREATE INDEX record_changes_record ON record_changes (record_id, changed_at)',
  );
  late final Index recordChangesChild = Index(
    'record_changes_child',
    'CREATE INDEX record_changes_child ON record_changes (child_id)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    children,
    episodes,
    episodeEvents,
    episodeParts,
    planItems,
    aidGivenTable,
    dayEntries,
    dayStates,
    exposures,
    planChanges,
    intakes,
    observations,
    attachments,
    recordChanges,
    deletedChildren,
    localValues,
    episodesChildStart,
    episodeEventsEpisode,
    episodeEventsChild,
    episodePartsEpisode,
    episodePartsChild,
    aidGivenEpisode,
    aidGivenChild,
    dayEntriesChildDay,
    dayStatesChildDay,
    exposuresChildDay,
    planItemsChild,
    planChangesChild,
    planChangesItem,
    intakesChildDay,
    intakesItemDay,
    observationsChildDay,
    observationsEpisode,
    observationsItem,
    attachmentsChild,
    attachmentsEpisode,
    attachmentsItem,
    recordChangesRecord,
    recordChangesChild,
  ];
}

typedef $$ChildrenTableCreateCompanionBuilder = ChildrenCompanion Function({
  required String id,
  required DateTime createdAt,
  required DateTime updatedAt,
  required int revision,
  required String deviceId,
  Value<String?> author,
  Value<DateTime?> deletedAt,
  required String name,
  required Day birthDate,
  Value<String?> variant,
  required int avatarColor,
  Value<Answer?> epilepsy,
  Value<int?> qtcMs,
  Value<Day?> qtcDate,
  Value<Answer?> apnea,
  Value<String?> anaesthesia,
  Value<String?> allergies,
  Value<String?> contacts,
  Value<String?> doctorPlan,
  Value<List<String>?> selectedFactors,
  Value<ChildOrigin> origin,
  Value<Day?> archiveDate,
  Value<DateTime?> consentConfirmedAt,
  Value<String?> usualEpisode,
  Value<String?> calming,
  Value<String?> feeding,
  Value<List<String>> enabledDetails,
  Value<String?> doNotGive,
  Value<List<EmergencyContact>> contactList,
  Value<Day?> doctorPlanChangedOn,
  Value<int> rowid,
});
typedef $$ChildrenTableUpdateCompanionBuilder = ChildrenCompanion Function({
  Value<String> id,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<int> revision,
  Value<String> deviceId,
  Value<String?> author,
  Value<DateTime?> deletedAt,
  Value<String> name,
  Value<Day> birthDate,
  Value<String?> variant,
  Value<int> avatarColor,
  Value<Answer?> epilepsy,
  Value<int?> qtcMs,
  Value<Day?> qtcDate,
  Value<Answer?> apnea,
  Value<String?> anaesthesia,
  Value<String?> allergies,
  Value<String?> contacts,
  Value<String?> doctorPlan,
  Value<List<String>?> selectedFactors,
  Value<ChildOrigin> origin,
  Value<Day?> archiveDate,
  Value<DateTime?> consentConfirmedAt,
  Value<String?> usualEpisode,
  Value<String?> calming,
  Value<String?> feeding,
  Value<List<String>> enabledDetails,
  Value<String?> doNotGive,
  Value<List<EmergencyContact>> contactList,
  Value<Day?> doctorPlanChangedOn,
  Value<int> rowid,
});

final class $$ChildrenTableReferences
    extends BaseReferences<_$AppDatabase, $ChildrenTable, Child> {
  $$ChildrenTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$EpisodesTable, List<Episode>> _episodesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.episodes,
    aliasName: 'children__id__episodes__child_id',
  );

  $$EpisodesTableProcessedTableManager get episodesRefs {
    final manager = $$EpisodesTableTableManager(
      $_db,
      $_db.episodes,
    ).filter((f) => f.childId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_episodesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$EpisodeEventsTable, List<EpisodeEvent>>
  _episodeEventsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.episodeEvents,
    aliasName: 'children__id__episode_events__child_id',
  );

  $$EpisodeEventsTableProcessedTableManager get episodeEventsRefs {
    final manager = $$EpisodeEventsTableTableManager(
      $_db,
      $_db.episodeEvents,
    ).filter((f) => f.childId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_episodeEventsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$EpisodePartsTable, List<EpisodePart>>
  _episodePartsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.episodeParts,
    aliasName: 'children__id__episode_parts__child_id',
  );

  $$EpisodePartsTableProcessedTableManager get episodePartsRefs {
    final manager = $$EpisodePartsTableTableManager(
      $_db,
      $_db.episodeParts,
    ).filter((f) => f.childId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_episodePartsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PlanItemsTable, List<PlanItem>>
  _planItemsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.planItems,
    aliasName: 'children__id__plan_items__child_id',
  );

  $$PlanItemsTableProcessedTableManager get planItemsRefs {
    final manager = $$PlanItemsTableTableManager(
      $_db,
      $_db.planItems,
    ).filter((f) => f.childId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_planItemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$AidGivenTableTable, List<AidGiven>>
  _aidGivenTableRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.aidGivenTable,
    aliasName: 'children__id__aid_given__child_id',
  );

  $$AidGivenTableTableProcessedTableManager get aidGivenTableRefs {
    final manager = $$AidGivenTableTableTableManager(
      $_db,
      $_db.aidGivenTable,
    ).filter((f) => f.childId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_aidGivenTableRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$DayEntriesTable, List<DayEntry>>
  _dayEntriesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.dayEntries,
    aliasName: 'children__id__day_entries__child_id',
  );

  $$DayEntriesTableProcessedTableManager get dayEntriesRefs {
    final manager = $$DayEntriesTableTableManager(
      $_db,
      $_db.dayEntries,
    ).filter((f) => f.childId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_dayEntriesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$DayStatesTable, List<DayState>>
  _dayStatesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.dayStates,
    aliasName: 'children__id__day_states__child_id',
  );

  $$DayStatesTableProcessedTableManager get dayStatesRefs {
    final manager = $$DayStatesTableTableManager(
      $_db,
      $_db.dayStates,
    ).filter((f) => f.childId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_dayStatesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ExposuresTable, List<Exposure>>
  _exposuresRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.exposures,
    aliasName: 'children__id__exposures__child_id',
  );

  $$ExposuresTableProcessedTableManager get exposuresRefs {
    final manager = $$ExposuresTableTableManager(
      $_db,
      $_db.exposures,
    ).filter((f) => f.childId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_exposuresRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PlanChangesTable, List<PlanChange>>
  _planChangesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.planChanges,
    aliasName: 'children__id__plan_changes__child_id',
  );

  $$PlanChangesTableProcessedTableManager get planChangesRefs {
    final manager = $$PlanChangesTableTableManager(
      $_db,
      $_db.planChanges,
    ).filter((f) => f.childId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_planChangesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$IntakesTable, List<Intake>> _intakesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.intakes,
    aliasName: 'children__id__intakes__child_id',
  );

  $$IntakesTableProcessedTableManager get intakesRefs {
    final manager = $$IntakesTableTableManager(
      $_db,
      $_db.intakes,
    ).filter((f) => f.childId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_intakesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ObservationsTable, List<Observation>>
  _observationsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.observations,
    aliasName: 'children__id__observations__child_id',
  );

  $$ObservationsTableProcessedTableManager get observationsRefs {
    final manager = $$ObservationsTableTableManager(
      $_db,
      $_db.observations,
    ).filter((f) => f.childId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_observationsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$AttachmentsTable, List<Attachment>>
  _attachmentsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.attachments,
    aliasName: 'children__id__attachments__child_id',
  );

  $$AttachmentsTableProcessedTableManager get attachmentsRefs {
    final manager = $$AttachmentsTableTableManager(
      $_db,
      $_db.attachments,
    ).filter((f) => f.childId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_attachmentsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$RecordChangesTable, List<RecordChange>>
  _recordChangesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.recordChanges,
    aliasName: 'children__id__record_changes__child_id',
  );

  $$RecordChangesTableProcessedTableManager get recordChangesRefs {
    final manager = $$RecordChangesTableTableManager(
      $_db,
      $_db.recordChanges,
    ).filter((f) => f.childId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_recordChangesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ChildrenTableFilterComposer
    extends Composer<_$AppDatabase, $ChildrenTable> {
  $$ChildrenTableFilterComposer({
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

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get createdAt =>
      $composableBuilder(
        column: $table.createdAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get updatedAt =>
      $composableBuilder(
        column: $table.updatedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get author => $composableBuilder(
    column: $table.author,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, int> get deletedAt =>
      $composableBuilder(
        column: $table.deletedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Day, Day, String> get birthDate =>
      $composableBuilder(
        column: $table.birthDate,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get variant => $composableBuilder(
    column: $table.variant,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get avatarColor => $composableBuilder(
    column: $table.avatarColor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Answer?, Answer, String> get epilepsy =>
      $composableBuilder(
        column: $table.epilepsy,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get qtcMs => $composableBuilder(
    column: $table.qtcMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Day?, Day, String> get qtcDate =>
      $composableBuilder(
        column: $table.qtcDate,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<Answer?, Answer, String> get apnea =>
      $composableBuilder(
        column: $table.apnea,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get anaesthesia => $composableBuilder(
    column: $table.anaesthesia,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get allergies => $composableBuilder(
    column: $table.allergies,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contacts => $composableBuilder(
    column: $table.contacts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get doctorPlan => $composableBuilder(
    column: $table.doctorPlan,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<List<String>?, List<String>, String>
  get selectedFactors => $composableBuilder(
    column: $table.selectedFactors,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<ChildOrigin, ChildOrigin, String> get origin =>
      $composableBuilder(
        column: $table.origin,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<Day?, Day, String> get archiveDate =>
      $composableBuilder(
        column: $table.archiveDate,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, int>
  get consentConfirmedAt => $composableBuilder(
    column: $table.consentConfirmedAt,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get usualEpisode => $composableBuilder(
    column: $table.usualEpisode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get calming => $composableBuilder(
    column: $table.calming,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get feeding => $composableBuilder(
    column: $table.feeding,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<List<String>, List<String>, String>
  get enabledDetails => $composableBuilder(
    column: $table.enabledDetails,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get doNotGive => $composableBuilder(
    column: $table.doNotGive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<
    List<EmergencyContact>,
    List<EmergencyContact>,
    String
  >
  get contactList => $composableBuilder(
    column: $table.contactList,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<Day?, Day, String> get doctorPlanChangedOn =>
      $composableBuilder(
        column: $table.doctorPlanChangedOn,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  Expression<bool> episodesRefs(
    Expression<bool> Function($$EpisodesTableFilterComposer f) f,
  ) {
    final $$EpisodesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.episodes,
      getReferencedColumn: (t) => t.childId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EpisodesTableFilterComposer(
            $db: $db,
            $table: $db.episodes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> episodeEventsRefs(
    Expression<bool> Function($$EpisodeEventsTableFilterComposer f) f,
  ) {
    final $$EpisodeEventsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.episodeEvents,
      getReferencedColumn: (t) => t.childId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EpisodeEventsTableFilterComposer(
            $db: $db,
            $table: $db.episodeEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> episodePartsRefs(
    Expression<bool> Function($$EpisodePartsTableFilterComposer f) f,
  ) {
    final $$EpisodePartsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.episodeParts,
      getReferencedColumn: (t) => t.childId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EpisodePartsTableFilterComposer(
            $db: $db,
            $table: $db.episodeParts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> planItemsRefs(
    Expression<bool> Function($$PlanItemsTableFilterComposer f) f,
  ) {
    final $$PlanItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.planItems,
      getReferencedColumn: (t) => t.childId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlanItemsTableFilterComposer(
            $db: $db,
            $table: $db.planItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> aidGivenTableRefs(
    Expression<bool> Function($$AidGivenTableTableFilterComposer f) f,
  ) {
    final $$AidGivenTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.aidGivenTable,
      getReferencedColumn: (t) => t.childId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AidGivenTableTableFilterComposer(
            $db: $db,
            $table: $db.aidGivenTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> dayEntriesRefs(
    Expression<bool> Function($$DayEntriesTableFilterComposer f) f,
  ) {
    final $$DayEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.dayEntries,
      getReferencedColumn: (t) => t.childId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DayEntriesTableFilterComposer(
            $db: $db,
            $table: $db.dayEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> dayStatesRefs(
    Expression<bool> Function($$DayStatesTableFilterComposer f) f,
  ) {
    final $$DayStatesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.dayStates,
      getReferencedColumn: (t) => t.childId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DayStatesTableFilterComposer(
            $db: $db,
            $table: $db.dayStates,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> exposuresRefs(
    Expression<bool> Function($$ExposuresTableFilterComposer f) f,
  ) {
    final $$ExposuresTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.exposures,
      getReferencedColumn: (t) => t.childId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExposuresTableFilterComposer(
            $db: $db,
            $table: $db.exposures,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> planChangesRefs(
    Expression<bool> Function($$PlanChangesTableFilterComposer f) f,
  ) {
    final $$PlanChangesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.planChanges,
      getReferencedColumn: (t) => t.childId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlanChangesTableFilterComposer(
            $db: $db,
            $table: $db.planChanges,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> intakesRefs(
    Expression<bool> Function($$IntakesTableFilterComposer f) f,
  ) {
    final $$IntakesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.intakes,
      getReferencedColumn: (t) => t.childId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IntakesTableFilterComposer(
            $db: $db,
            $table: $db.intakes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> observationsRefs(
    Expression<bool> Function($$ObservationsTableFilterComposer f) f,
  ) {
    final $$ObservationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.observations,
      getReferencedColumn: (t) => t.childId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ObservationsTableFilterComposer(
            $db: $db,
            $table: $db.observations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> attachmentsRefs(
    Expression<bool> Function($$AttachmentsTableFilterComposer f) f,
  ) {
    final $$AttachmentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.attachments,
      getReferencedColumn: (t) => t.childId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AttachmentsTableFilterComposer(
            $db: $db,
            $table: $db.attachments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> recordChangesRefs(
    Expression<bool> Function($$RecordChangesTableFilterComposer f) f,
  ) {
    final $$RecordChangesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.recordChanges,
      getReferencedColumn: (t) => t.childId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecordChangesTableFilterComposer(
            $db: $db,
            $table: $db.recordChanges,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ChildrenTableOrderingComposer
    extends Composer<_$AppDatabase, $ChildrenTable> {
  $$ChildrenTableOrderingComposer({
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

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get author => $composableBuilder(
    column: $table.author,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get birthDate => $composableBuilder(
    column: $table.birthDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get variant => $composableBuilder(
    column: $table.variant,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get avatarColor => $composableBuilder(
    column: $table.avatarColor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get epilepsy => $composableBuilder(
    column: $table.epilepsy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get qtcMs => $composableBuilder(
    column: $table.qtcMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get qtcDate => $composableBuilder(
    column: $table.qtcDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get apnea => $composableBuilder(
    column: $table.apnea,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get anaesthesia => $composableBuilder(
    column: $table.anaesthesia,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get allergies => $composableBuilder(
    column: $table.allergies,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contacts => $composableBuilder(
    column: $table.contacts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get doctorPlan => $composableBuilder(
    column: $table.doctorPlan,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get selectedFactors => $composableBuilder(
    column: $table.selectedFactors,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get archiveDate => $composableBuilder(
    column: $table.archiveDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get consentConfirmedAt => $composableBuilder(
    column: $table.consentConfirmedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get usualEpisode => $composableBuilder(
    column: $table.usualEpisode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get calming => $composableBuilder(
    column: $table.calming,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get feeding => $composableBuilder(
    column: $table.feeding,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get enabledDetails => $composableBuilder(
    column: $table.enabledDetails,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get doNotGive => $composableBuilder(
    column: $table.doNotGive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contactList => $composableBuilder(
    column: $table.contactList,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get doctorPlanChangedOn => $composableBuilder(
    column: $table.doctorPlanChangedOn,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ChildrenTableAnnotationComposer
    extends Composer<_$AppDatabase, $ChildrenTable> {
  $$ChildrenTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get revision =>
      $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  GeneratedColumn<String> get author =>
      $composableBuilder(column: $table.author, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime?, int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Day, String> get birthDate =>
      $composableBuilder(column: $table.birthDate, builder: (column) => column);

  GeneratedColumn<String> get variant =>
      $composableBuilder(column: $table.variant, builder: (column) => column);

  GeneratedColumn<int> get avatarColor => $composableBuilder(
    column: $table.avatarColor,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<Answer?, String> get epilepsy =>
      $composableBuilder(column: $table.epilepsy, builder: (column) => column);

  GeneratedColumn<int> get qtcMs =>
      $composableBuilder(column: $table.qtcMs, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Day?, String> get qtcDate =>
      $composableBuilder(column: $table.qtcDate, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Answer?, String> get apnea =>
      $composableBuilder(column: $table.apnea, builder: (column) => column);

  GeneratedColumn<String> get anaesthesia => $composableBuilder(
    column: $table.anaesthesia,
    builder: (column) => column,
  );

  GeneratedColumn<String> get allergies =>
      $composableBuilder(column: $table.allergies, builder: (column) => column);

  GeneratedColumn<String> get contacts =>
      $composableBuilder(column: $table.contacts, builder: (column) => column);

  GeneratedColumn<String> get doctorPlan => $composableBuilder(
    column: $table.doctorPlan,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<List<String>?, String> get selectedFactors =>
      $composableBuilder(
        column: $table.selectedFactors,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<ChildOrigin, String> get origin =>
      $composableBuilder(column: $table.origin, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Day?, String> get archiveDate =>
      $composableBuilder(
        column: $table.archiveDate,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<DateTime?, int> get consentConfirmedAt =>
      $composableBuilder(
        column: $table.consentConfirmedAt,
        builder: (column) => column,
      );

  GeneratedColumn<String> get usualEpisode => $composableBuilder(
    column: $table.usualEpisode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get calming =>
      $composableBuilder(column: $table.calming, builder: (column) => column);

  GeneratedColumn<String> get feeding =>
      $composableBuilder(column: $table.feeding, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<String>, String> get enabledDetails =>
      $composableBuilder(
        column: $table.enabledDetails,
        builder: (column) => column,
      );

  GeneratedColumn<String> get doNotGive =>
      $composableBuilder(column: $table.doNotGive, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<EmergencyContact>, String>
  get contactList => $composableBuilder(
    column: $table.contactList,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<Day?, String> get doctorPlanChangedOn =>
      $composableBuilder(
        column: $table.doctorPlanChangedOn,
        builder: (column) => column,
      );

  Expression<T> episodesRefs<T extends Object>(
    Expression<T> Function($$EpisodesTableAnnotationComposer a) f,
  ) {
    final $$EpisodesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.episodes,
      getReferencedColumn: (t) => t.childId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EpisodesTableAnnotationComposer(
            $db: $db,
            $table: $db.episodes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> episodeEventsRefs<T extends Object>(
    Expression<T> Function($$EpisodeEventsTableAnnotationComposer a) f,
  ) {
    final $$EpisodeEventsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.episodeEvents,
      getReferencedColumn: (t) => t.childId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EpisodeEventsTableAnnotationComposer(
            $db: $db,
            $table: $db.episodeEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> episodePartsRefs<T extends Object>(
    Expression<T> Function($$EpisodePartsTableAnnotationComposer a) f,
  ) {
    final $$EpisodePartsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.episodeParts,
      getReferencedColumn: (t) => t.childId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EpisodePartsTableAnnotationComposer(
            $db: $db,
            $table: $db.episodeParts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> planItemsRefs<T extends Object>(
    Expression<T> Function($$PlanItemsTableAnnotationComposer a) f,
  ) {
    final $$PlanItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.planItems,
      getReferencedColumn: (t) => t.childId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlanItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.planItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> aidGivenTableRefs<T extends Object>(
    Expression<T> Function($$AidGivenTableTableAnnotationComposer a) f,
  ) {
    final $$AidGivenTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.aidGivenTable,
      getReferencedColumn: (t) => t.childId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AidGivenTableTableAnnotationComposer(
            $db: $db,
            $table: $db.aidGivenTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> dayEntriesRefs<T extends Object>(
    Expression<T> Function($$DayEntriesTableAnnotationComposer a) f,
  ) {
    final $$DayEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.dayEntries,
      getReferencedColumn: (t) => t.childId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DayEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.dayEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> dayStatesRefs<T extends Object>(
    Expression<T> Function($$DayStatesTableAnnotationComposer a) f,
  ) {
    final $$DayStatesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.dayStates,
      getReferencedColumn: (t) => t.childId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DayStatesTableAnnotationComposer(
            $db: $db,
            $table: $db.dayStates,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> exposuresRefs<T extends Object>(
    Expression<T> Function($$ExposuresTableAnnotationComposer a) f,
  ) {
    final $$ExposuresTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.exposures,
      getReferencedColumn: (t) => t.childId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExposuresTableAnnotationComposer(
            $db: $db,
            $table: $db.exposures,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> planChangesRefs<T extends Object>(
    Expression<T> Function($$PlanChangesTableAnnotationComposer a) f,
  ) {
    final $$PlanChangesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.planChanges,
      getReferencedColumn: (t) => t.childId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlanChangesTableAnnotationComposer(
            $db: $db,
            $table: $db.planChanges,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> intakesRefs<T extends Object>(
    Expression<T> Function($$IntakesTableAnnotationComposer a) f,
  ) {
    final $$IntakesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.intakes,
      getReferencedColumn: (t) => t.childId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IntakesTableAnnotationComposer(
            $db: $db,
            $table: $db.intakes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> observationsRefs<T extends Object>(
    Expression<T> Function($$ObservationsTableAnnotationComposer a) f,
  ) {
    final $$ObservationsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.observations,
      getReferencedColumn: (t) => t.childId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ObservationsTableAnnotationComposer(
            $db: $db,
            $table: $db.observations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> attachmentsRefs<T extends Object>(
    Expression<T> Function($$AttachmentsTableAnnotationComposer a) f,
  ) {
    final $$AttachmentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.attachments,
      getReferencedColumn: (t) => t.childId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AttachmentsTableAnnotationComposer(
            $db: $db,
            $table: $db.attachments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> recordChangesRefs<T extends Object>(
    Expression<T> Function($$RecordChangesTableAnnotationComposer a) f,
  ) {
    final $$RecordChangesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.recordChanges,
      getReferencedColumn: (t) => t.childId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecordChangesTableAnnotationComposer(
            $db: $db,
            $table: $db.recordChanges,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ChildrenTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ChildrenTable,
          Child,
          $$ChildrenTableFilterComposer,
          $$ChildrenTableOrderingComposer,
          $$ChildrenTableAnnotationComposer,
          $$ChildrenTableCreateCompanionBuilder,
          $$ChildrenTableUpdateCompanionBuilder,
          (Child, $$ChildrenTableReferences),
          Child,
          PrefetchHooks Function({
            bool episodesRefs,
            bool episodeEventsRefs,
            bool episodePartsRefs,
            bool planItemsRefs,
            bool aidGivenTableRefs,
            bool dayEntriesRefs,
            bool dayStatesRefs,
            bool exposuresRefs,
            bool planChangesRefs,
            bool intakesRefs,
            bool observationsRefs,
            bool attachmentsRefs,
            bool recordChangesRefs,
          })
        > {
  $$ChildrenTableTableManager(_$AppDatabase db, $ChildrenTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ChildrenTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ChildrenTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ChildrenTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<String> deviceId = const Value.absent(),
                Value<String?> author = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<Day> birthDate = const Value.absent(),
                Value<String?> variant = const Value.absent(),
                Value<int> avatarColor = const Value.absent(),
                Value<Answer?> epilepsy = const Value.absent(),
                Value<int?> qtcMs = const Value.absent(),
                Value<Day?> qtcDate = const Value.absent(),
                Value<Answer?> apnea = const Value.absent(),
                Value<String?> anaesthesia = const Value.absent(),
                Value<String?> allergies = const Value.absent(),
                Value<String?> contacts = const Value.absent(),
                Value<String?> doctorPlan = const Value.absent(),
                Value<List<String>?> selectedFactors = const Value.absent(),
                Value<ChildOrigin> origin = const Value.absent(),
                Value<Day?> archiveDate = const Value.absent(),
                Value<DateTime?> consentConfirmedAt = const Value.absent(),
                Value<String?> usualEpisode = const Value.absent(),
                Value<String?> calming = const Value.absent(),
                Value<String?> feeding = const Value.absent(),
                Value<List<String>> enabledDetails = const Value.absent(),
                Value<String?> doNotGive = const Value.absent(),
                Value<List<EmergencyContact>> contactList =
                    const Value.absent(),
                Value<Day?> doctorPlanChangedOn = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ChildrenCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                deviceId: deviceId,
                author: author,
                deletedAt: deletedAt,
                name: name,
                birthDate: birthDate,
                variant: variant,
                avatarColor: avatarColor,
                epilepsy: epilepsy,
                qtcMs: qtcMs,
                qtcDate: qtcDate,
                apnea: apnea,
                anaesthesia: anaesthesia,
                allergies: allergies,
                contacts: contacts,
                doctorPlan: doctorPlan,
                selectedFactors: selectedFactors,
                origin: origin,
                archiveDate: archiveDate,
                consentConfirmedAt: consentConfirmedAt,
                usualEpisode: usualEpisode,
                calming: calming,
                feeding: feeding,
                enabledDetails: enabledDetails,
                doNotGive: doNotGive,
                contactList: contactList,
                doctorPlanChangedOn: doctorPlanChangedOn,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime createdAt,
                required DateTime updatedAt,
                required int revision,
                required String deviceId,
                Value<String?> author = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                required String name,
                required Day birthDate,
                Value<String?> variant = const Value.absent(),
                required int avatarColor,
                Value<Answer?> epilepsy = const Value.absent(),
                Value<int?> qtcMs = const Value.absent(),
                Value<Day?> qtcDate = const Value.absent(),
                Value<Answer?> apnea = const Value.absent(),
                Value<String?> anaesthesia = const Value.absent(),
                Value<String?> allergies = const Value.absent(),
                Value<String?> contacts = const Value.absent(),
                Value<String?> doctorPlan = const Value.absent(),
                Value<List<String>?> selectedFactors = const Value.absent(),
                Value<ChildOrigin> origin = const Value.absent(),
                Value<Day?> archiveDate = const Value.absent(),
                Value<DateTime?> consentConfirmedAt = const Value.absent(),
                Value<String?> usualEpisode = const Value.absent(),
                Value<String?> calming = const Value.absent(),
                Value<String?> feeding = const Value.absent(),
                Value<List<String>> enabledDetails = const Value.absent(),
                Value<String?> doNotGive = const Value.absent(),
                Value<List<EmergencyContact>> contactList =
                    const Value.absent(),
                Value<Day?> doctorPlanChangedOn = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ChildrenCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                deviceId: deviceId,
                author: author,
                deletedAt: deletedAt,
                name: name,
                birthDate: birthDate,
                variant: variant,
                avatarColor: avatarColor,
                epilepsy: epilepsy,
                qtcMs: qtcMs,
                qtcDate: qtcDate,
                apnea: apnea,
                anaesthesia: anaesthesia,
                allergies: allergies,
                contacts: contacts,
                doctorPlan: doctorPlan,
                selectedFactors: selectedFactors,
                origin: origin,
                archiveDate: archiveDate,
                consentConfirmedAt: consentConfirmedAt,
                usualEpisode: usualEpisode,
                calming: calming,
                feeding: feeding,
                enabledDetails: enabledDetails,
                doNotGive: doNotGive,
                contactList: contactList,
                doctorPlanChangedOn: doctorPlanChangedOn,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ChildrenTable, Child>(table),
                  $$ChildrenTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                episodesRefs = false,
                episodeEventsRefs = false,
                episodePartsRefs = false,
                planItemsRefs = false,
                aidGivenTableRefs = false,
                dayEntriesRefs = false,
                dayStatesRefs = false,
                exposuresRefs = false,
                planChangesRefs = false,
                intakesRefs = false,
                observationsRefs = false,
                attachmentsRefs = false,
                recordChangesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (episodesRefs) db.episodes,
                    if (episodeEventsRefs) db.episodeEvents,
                    if (episodePartsRefs) db.episodeParts,
                    if (planItemsRefs) db.planItems,
                    if (aidGivenTableRefs) db.aidGivenTable,
                    if (dayEntriesRefs) db.dayEntries,
                    if (dayStatesRefs) db.dayStates,
                    if (exposuresRefs) db.exposures,
                    if (planChangesRefs) db.planChanges,
                    if (intakesRefs) db.intakes,
                    if (observationsRefs) db.observations,
                    if (attachmentsRefs) db.attachments,
                    if (recordChangesRefs) db.recordChanges,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (episodesRefs)
                        await $_getPrefetchedDataByColumns<
                          Child,
                          $ChildrenTable,
                          Episode,
                          $EpisodesTable
                        >(
                          currentTable: table,
                          referencedTable: $$ChildrenTableReferences
                              ._episodesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ChildrenTableReferences(
                                db,
                                table,
                                p0,
                              ).episodesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'child_id',
                          typedResults: items,
                        ),
                      if (episodeEventsRefs)
                        await $_getPrefetchedDataByColumns<
                          Child,
                          $ChildrenTable,
                          EpisodeEvent,
                          $EpisodeEventsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ChildrenTableReferences
                              ._episodeEventsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ChildrenTableReferences(
                                db,
                                table,
                                p0,
                              ).episodeEventsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'child_id',
                          typedResults: items,
                        ),
                      if (episodePartsRefs)
                        await $_getPrefetchedDataByColumns<
                          Child,
                          $ChildrenTable,
                          EpisodePart,
                          $EpisodePartsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ChildrenTableReferences
                              ._episodePartsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ChildrenTableReferences(
                                db,
                                table,
                                p0,
                              ).episodePartsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'child_id',
                          typedResults: items,
                        ),
                      if (planItemsRefs)
                        await $_getPrefetchedDataByColumns<
                          Child,
                          $ChildrenTable,
                          PlanItem,
                          $PlanItemsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ChildrenTableReferences
                              ._planItemsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ChildrenTableReferences(
                                db,
                                table,
                                p0,
                              ).planItemsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'child_id',
                          typedResults: items,
                        ),
                      if (aidGivenTableRefs)
                        await $_getPrefetchedDataByColumns<
                          Child,
                          $ChildrenTable,
                          AidGiven,
                          $AidGivenTableTable
                        >(
                          currentTable: table,
                          referencedTable: $$ChildrenTableReferences
                              ._aidGivenTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ChildrenTableReferences(
                                db,
                                table,
                                p0,
                              ).aidGivenTableRefs,
                          currentColumn: 'id',
                          referencedColumn: 'child_id',
                          typedResults: items,
                        ),
                      if (dayEntriesRefs)
                        await $_getPrefetchedDataByColumns<
                          Child,
                          $ChildrenTable,
                          DayEntry,
                          $DayEntriesTable
                        >(
                          currentTable: table,
                          referencedTable: $$ChildrenTableReferences
                              ._dayEntriesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ChildrenTableReferences(
                                db,
                                table,
                                p0,
                              ).dayEntriesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'child_id',
                          typedResults: items,
                        ),
                      if (dayStatesRefs)
                        await $_getPrefetchedDataByColumns<
                          Child,
                          $ChildrenTable,
                          DayState,
                          $DayStatesTable
                        >(
                          currentTable: table,
                          referencedTable: $$ChildrenTableReferences
                              ._dayStatesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ChildrenTableReferences(
                                db,
                                table,
                                p0,
                              ).dayStatesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'child_id',
                          typedResults: items,
                        ),
                      if (exposuresRefs)
                        await $_getPrefetchedDataByColumns<
                          Child,
                          $ChildrenTable,
                          Exposure,
                          $ExposuresTable
                        >(
                          currentTable: table,
                          referencedTable: $$ChildrenTableReferences
                              ._exposuresRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ChildrenTableReferences(
                                db,
                                table,
                                p0,
                              ).exposuresRefs,
                          currentColumn: 'id',
                          referencedColumn: 'child_id',
                          typedResults: items,
                        ),
                      if (planChangesRefs)
                        await $_getPrefetchedDataByColumns<
                          Child,
                          $ChildrenTable,
                          PlanChange,
                          $PlanChangesTable
                        >(
                          currentTable: table,
                          referencedTable: $$ChildrenTableReferences
                              ._planChangesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ChildrenTableReferences(
                                db,
                                table,
                                p0,
                              ).planChangesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'child_id',
                          typedResults: items,
                        ),
                      if (intakesRefs)
                        await $_getPrefetchedDataByColumns<
                          Child,
                          $ChildrenTable,
                          Intake,
                          $IntakesTable
                        >(
                          currentTable: table,
                          referencedTable: $$ChildrenTableReferences
                              ._intakesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ChildrenTableReferences(
                                db,
                                table,
                                p0,
                              ).intakesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'child_id',
                          typedResults: items,
                        ),
                      if (observationsRefs)
                        await $_getPrefetchedDataByColumns<
                          Child,
                          $ChildrenTable,
                          Observation,
                          $ObservationsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ChildrenTableReferences
                              ._observationsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ChildrenTableReferences(
                                db,
                                table,
                                p0,
                              ).observationsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'child_id',
                          typedResults: items,
                        ),
                      if (attachmentsRefs)
                        await $_getPrefetchedDataByColumns<
                          Child,
                          $ChildrenTable,
                          Attachment,
                          $AttachmentsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ChildrenTableReferences
                              ._attachmentsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ChildrenTableReferences(
                                db,
                                table,
                                p0,
                              ).attachmentsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'child_id',
                          typedResults: items,
                        ),
                      if (recordChangesRefs)
                        await $_getPrefetchedDataByColumns<
                          Child,
                          $ChildrenTable,
                          RecordChange,
                          $RecordChangesTable
                        >(
                          currentTable: table,
                          referencedTable: $$ChildrenTableReferences
                              ._recordChangesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ChildrenTableReferences(
                                db,
                                table,
                                p0,
                              ).recordChangesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'child_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ChildrenTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ChildrenTable,
      Child,
      $$ChildrenTableFilterComposer,
      $$ChildrenTableOrderingComposer,
      $$ChildrenTableAnnotationComposer,
      $$ChildrenTableCreateCompanionBuilder,
      $$ChildrenTableUpdateCompanionBuilder,
      (Child, $$ChildrenTableReferences),
      Child,
      PrefetchHooks Function({
        bool episodesRefs,
        bool episodeEventsRefs,
        bool episodePartsRefs,
        bool planItemsRefs,
        bool aidGivenTableRefs,
        bool dayEntriesRefs,
        bool dayStatesRefs,
        bool exposuresRefs,
        bool planChangesRefs,
        bool intakesRefs,
        bool observationsRefs,
        bool attachmentsRefs,
        bool recordChangesRefs,
      })
    >;
typedef $$EpisodesTableCreateCompanionBuilder = EpisodesCompanion Function({
  required String childId,
  required String id,
  required DateTime createdAt,
  required DateTime updatedAt,
  required int revision,
  required String deviceId,
  Value<String?> author,
  Value<DateTime?> deletedAt,
  required DateTime startedAt,
  required int startedAtOffset,
  required StartPrecision startPrecision,
  Value<DateTime?> endedAt,
  Value<int?> endedAtOffset,
  Value<EpisodeEnding?> ending,
  required EpisodeType type,
  Value<Severity?> severity,
  Value<bool?> pain,
  Value<bool?> breathing,
  Value<Answer?> seizureOpinion,
  Value<AidEffect?> aidEffect,
  Value<String?> note,
  Value<BeforeAnswer?> beforeAnswer,
  Value<EndPrecision?> endPrecision,
  Value<String?> ownType,
  Value<int?> approximateCount,
  Value<String?> continuesEpisodeId,
  Value<String?> joinedIntoId,
  Value<String?> movedToId,
  Value<Place?> place,
  Value<Answer?> doctorConfirmed,
  Value<Answer?> responds,
  Value<Answer?> colourChange,
  Value<Answer?> breathingPause,
  Value<Answer?> stridor,
  Value<Answer?> swallowing,
  Value<Answer?> backToUsual,
  Value<int> rowid,
});
typedef $$EpisodesTableUpdateCompanionBuilder = EpisodesCompanion Function({
  Value<String> childId,
  Value<String> id,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<int> revision,
  Value<String> deviceId,
  Value<String?> author,
  Value<DateTime?> deletedAt,
  Value<DateTime> startedAt,
  Value<int> startedAtOffset,
  Value<StartPrecision> startPrecision,
  Value<DateTime?> endedAt,
  Value<int?> endedAtOffset,
  Value<EpisodeEnding?> ending,
  Value<EpisodeType> type,
  Value<Severity?> severity,
  Value<bool?> pain,
  Value<bool?> breathing,
  Value<Answer?> seizureOpinion,
  Value<AidEffect?> aidEffect,
  Value<String?> note,
  Value<BeforeAnswer?> beforeAnswer,
  Value<EndPrecision?> endPrecision,
  Value<String?> ownType,
  Value<int?> approximateCount,
  Value<String?> continuesEpisodeId,
  Value<String?> joinedIntoId,
  Value<String?> movedToId,
  Value<Place?> place,
  Value<Answer?> doctorConfirmed,
  Value<Answer?> responds,
  Value<Answer?> colourChange,
  Value<Answer?> breathingPause,
  Value<Answer?> stridor,
  Value<Answer?> swallowing,
  Value<Answer?> backToUsual,
  Value<int> rowid,
});

final class $$EpisodesTableReferences
    extends BaseReferences<_$AppDatabase, $EpisodesTable, Episode> {
  $$EpisodesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ChildrenTable _childIdTable(_$AppDatabase db) =>
      db.children.createAlias('episodes__child_id__children__id');

  $$ChildrenTableProcessedTableManager get childId {
    final $_column = $_itemColumn<String>('child_id')!;

    final manager = $$ChildrenTableTableManager(
      $_db,
      $_db.children,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_childIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $EpisodesTable _continuesEpisodeIdTable(_$AppDatabase db) =>
      db.episodes.createAlias('episodes__continues_episode_id__episodes__id');

  $$EpisodesTableProcessedTableManager? get continuesEpisodeId {
    final $_column = $_itemColumn<String>('continues_episode_id');
    if ($_column == null) return null;
    final manager = $$EpisodesTableTableManager(
      $_db,
      $_db.episodes,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_continuesEpisodeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $EpisodesTable _joinedIntoIdTable(_$AppDatabase db) =>
      db.episodes.createAlias('episodes__joined_into_id__episodes__id');

  $$EpisodesTableProcessedTableManager? get joinedIntoId {
    final $_column = $_itemColumn<String>('joined_into_id');
    if ($_column == null) return null;
    final manager = $$EpisodesTableTableManager(
      $_db,
      $_db.episodes,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_joinedIntoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$EpisodeEventsTable, List<EpisodeEvent>>
  _episodeEventsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.episodeEvents,
    aliasName: 'episodes__id__episode_events__episode_id',
  );

  $$EpisodeEventsTableProcessedTableManager get episodeEventsRefs {
    final manager = $$EpisodeEventsTableTableManager(
      $_db,
      $_db.episodeEvents,
    ).filter((f) => f.episodeId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_episodeEventsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$EpisodePartsTable, List<EpisodePart>>
  _episodePartsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.episodeParts,
    aliasName: 'episodes__id__episode_parts__episode_id',
  );

  $$EpisodePartsTableProcessedTableManager get episodePartsRefs {
    final manager = $$EpisodePartsTableTableManager(
      $_db,
      $_db.episodeParts,
    ).filter((f) => f.episodeId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_episodePartsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$AidGivenTableTable, List<AidGiven>>
  _aidGivenTableRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.aidGivenTable,
    aliasName: 'episodes__id__aid_given__episode_id',
  );

  $$AidGivenTableTableProcessedTableManager get aidGivenTableRefs {
    final manager = $$AidGivenTableTableTableManager(
      $_db,
      $_db.aidGivenTable,
    ).filter((f) => f.episodeId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_aidGivenTableRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ObservationsTable, List<Observation>>
  _observationsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.observations,
    aliasName: 'episodes__id__observations__episode_id',
  );

  $$ObservationsTableProcessedTableManager get observationsRefs {
    final manager = $$ObservationsTableTableManager(
      $_db,
      $_db.observations,
    ).filter((f) => f.episodeId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_observationsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$AttachmentsTable, List<Attachment>>
  _attachmentsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.attachments,
    aliasName: 'episodes__id__attachments__episode_id',
  );

  $$AttachmentsTableProcessedTableManager get attachmentsRefs {
    final manager = $$AttachmentsTableTableManager(
      $_db,
      $_db.attachments,
    ).filter((f) => f.episodeId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_attachmentsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$EpisodesTableFilterComposer
    extends Composer<_$AppDatabase, $EpisodesTable> {
  $$EpisodesTableFilterComposer({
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

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get createdAt =>
      $composableBuilder(
        column: $table.createdAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get updatedAt =>
      $composableBuilder(
        column: $table.updatedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get author => $composableBuilder(
    column: $table.author,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, int> get deletedAt =>
      $composableBuilder(
        column: $table.deletedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get startedAt =>
      $composableBuilder(
        column: $table.startedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get startedAtOffset => $composableBuilder(
    column: $table.startedAtOffset,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<StartPrecision, StartPrecision, String>
  get startPrecision => $composableBuilder(
    column: $table.startPrecision,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, int> get endedAt =>
      $composableBuilder(
        column: $table.endedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get endedAtOffset => $composableBuilder(
    column: $table.endedAtOffset,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<EpisodeEnding?, EpisodeEnding, String>
  get ending => $composableBuilder(
    column: $table.ending,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<EpisodeType, EpisodeType, String> get type =>
      $composableBuilder(
        column: $table.type,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<Severity?, Severity, String> get severity =>
      $composableBuilder(
        column: $table.severity,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<bool> get pain => $composableBuilder(
    column: $table.pain,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get breathing => $composableBuilder(
    column: $table.breathing,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Answer?, Answer, String> get seizureOpinion =>
      $composableBuilder(
        column: $table.seizureOpinion,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<AidEffect?, AidEffect, String> get aidEffect =>
      $composableBuilder(
        column: $table.aidEffect,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<BeforeAnswer?, BeforeAnswer, String>
  get beforeAnswer => $composableBuilder(
    column: $table.beforeAnswer,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<EndPrecision?, EndPrecision, String>
  get endPrecision => $composableBuilder(
    column: $table.endPrecision,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get ownType => $composableBuilder(
    column: $table.ownType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get approximateCount => $composableBuilder(
    column: $table.approximateCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get movedToId => $composableBuilder(
    column: $table.movedToId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Place?, Place, String> get place =>
      $composableBuilder(
        column: $table.place,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<Answer?, Answer, String> get doctorConfirmed =>
      $composableBuilder(
        column: $table.doctorConfirmed,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<Answer?, Answer, String> get responds =>
      $composableBuilder(
        column: $table.responds,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<Answer?, Answer, String> get colourChange =>
      $composableBuilder(
        column: $table.colourChange,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<Answer?, Answer, String> get breathingPause =>
      $composableBuilder(
        column: $table.breathingPause,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<Answer?, Answer, String> get stridor =>
      $composableBuilder(
        column: $table.stridor,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<Answer?, Answer, String> get swallowing =>
      $composableBuilder(
        column: $table.swallowing,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<Answer?, Answer, String> get backToUsual =>
      $composableBuilder(
        column: $table.backToUsual,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  $$ChildrenTableFilterComposer get childId {
    final $$ChildrenTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.childId,
      referencedTable: $db.children,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChildrenTableFilterComposer(
            $db: $db,
            $table: $db.children,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$EpisodesTableFilterComposer get continuesEpisodeId {
    final $$EpisodesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.continuesEpisodeId,
      referencedTable: $db.episodes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EpisodesTableFilterComposer(
            $db: $db,
            $table: $db.episodes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$EpisodesTableFilterComposer get joinedIntoId {
    final $$EpisodesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.joinedIntoId,
      referencedTable: $db.episodes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EpisodesTableFilterComposer(
            $db: $db,
            $table: $db.episodes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> episodeEventsRefs(
    Expression<bool> Function($$EpisodeEventsTableFilterComposer f) f,
  ) {
    final $$EpisodeEventsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.episodeEvents,
      getReferencedColumn: (t) => t.episodeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EpisodeEventsTableFilterComposer(
            $db: $db,
            $table: $db.episodeEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> episodePartsRefs(
    Expression<bool> Function($$EpisodePartsTableFilterComposer f) f,
  ) {
    final $$EpisodePartsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.episodeParts,
      getReferencedColumn: (t) => t.episodeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EpisodePartsTableFilterComposer(
            $db: $db,
            $table: $db.episodeParts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> aidGivenTableRefs(
    Expression<bool> Function($$AidGivenTableTableFilterComposer f) f,
  ) {
    final $$AidGivenTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.aidGivenTable,
      getReferencedColumn: (t) => t.episodeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AidGivenTableTableFilterComposer(
            $db: $db,
            $table: $db.aidGivenTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> observationsRefs(
    Expression<bool> Function($$ObservationsTableFilterComposer f) f,
  ) {
    final $$ObservationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.observations,
      getReferencedColumn: (t) => t.episodeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ObservationsTableFilterComposer(
            $db: $db,
            $table: $db.observations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> attachmentsRefs(
    Expression<bool> Function($$AttachmentsTableFilterComposer f) f,
  ) {
    final $$AttachmentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.attachments,
      getReferencedColumn: (t) => t.episodeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AttachmentsTableFilterComposer(
            $db: $db,
            $table: $db.attachments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$EpisodesTableOrderingComposer
    extends Composer<_$AppDatabase, $EpisodesTable> {
  $$EpisodesTableOrderingComposer({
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

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get author => $composableBuilder(
    column: $table.author,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startedAtOffset => $composableBuilder(
    column: $table.startedAtOffset,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startPrecision => $composableBuilder(
    column: $table.startPrecision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get endedAt => $composableBuilder(
    column: $table.endedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get endedAtOffset => $composableBuilder(
    column: $table.endedAtOffset,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ending => $composableBuilder(
    column: $table.ending,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get severity => $composableBuilder(
    column: $table.severity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get pain => $composableBuilder(
    column: $table.pain,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get breathing => $composableBuilder(
    column: $table.breathing,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get seizureOpinion => $composableBuilder(
    column: $table.seizureOpinion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get aidEffect => $composableBuilder(
    column: $table.aidEffect,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get beforeAnswer => $composableBuilder(
    column: $table.beforeAnswer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get endPrecision => $composableBuilder(
    column: $table.endPrecision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ownType => $composableBuilder(
    column: $table.ownType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get approximateCount => $composableBuilder(
    column: $table.approximateCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get movedToId => $composableBuilder(
    column: $table.movedToId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get place => $composableBuilder(
    column: $table.place,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get doctorConfirmed => $composableBuilder(
    column: $table.doctorConfirmed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get responds => $composableBuilder(
    column: $table.responds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get colourChange => $composableBuilder(
    column: $table.colourChange,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get breathingPause => $composableBuilder(
    column: $table.breathingPause,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get stridor => $composableBuilder(
    column: $table.stridor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get swallowing => $composableBuilder(
    column: $table.swallowing,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get backToUsual => $composableBuilder(
    column: $table.backToUsual,
    builder: (column) => ColumnOrderings(column),
  );

  $$ChildrenTableOrderingComposer get childId {
    final $$ChildrenTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.childId,
      referencedTable: $db.children,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChildrenTableOrderingComposer(
            $db: $db,
            $table: $db.children,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$EpisodesTableOrderingComposer get continuesEpisodeId {
    final $$EpisodesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.continuesEpisodeId,
      referencedTable: $db.episodes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EpisodesTableOrderingComposer(
            $db: $db,
            $table: $db.episodes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$EpisodesTableOrderingComposer get joinedIntoId {
    final $$EpisodesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.joinedIntoId,
      referencedTable: $db.episodes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EpisodesTableOrderingComposer(
            $db: $db,
            $table: $db.episodes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EpisodesTableAnnotationComposer
    extends Composer<_$AppDatabase, $EpisodesTable> {
  $$EpisodesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get revision =>
      $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  GeneratedColumn<String> get author =>
      $composableBuilder(column: $table.author, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime?, int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<int> get startedAtOffset => $composableBuilder(
    column: $table.startedAtOffset,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<StartPrecision, String> get startPrecision =>
      $composableBuilder(
        column: $table.startPrecision,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<DateTime?, int> get endedAt =>
      $composableBuilder(column: $table.endedAt, builder: (column) => column);

  GeneratedColumn<int> get endedAtOffset => $composableBuilder(
    column: $table.endedAtOffset,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<EpisodeEnding?, String> get ending =>
      $composableBuilder(column: $table.ending, builder: (column) => column);

  GeneratedColumnWithTypeConverter<EpisodeType, String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Severity?, String> get severity =>
      $composableBuilder(column: $table.severity, builder: (column) => column);

  GeneratedColumn<bool> get pain =>
      $composableBuilder(column: $table.pain, builder: (column) => column);

  GeneratedColumn<bool> get breathing =>
      $composableBuilder(column: $table.breathing, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Answer?, String> get seizureOpinion =>
      $composableBuilder(
        column: $table.seizureOpinion,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<AidEffect?, String> get aidEffect =>
      $composableBuilder(column: $table.aidEffect, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumnWithTypeConverter<BeforeAnswer?, String> get beforeAnswer =>
      $composableBuilder(
        column: $table.beforeAnswer,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<EndPrecision?, String> get endPrecision =>
      $composableBuilder(
        column: $table.endPrecision,
        builder: (column) => column,
      );

  GeneratedColumn<String> get ownType =>
      $composableBuilder(column: $table.ownType, builder: (column) => column);

  GeneratedColumn<int> get approximateCount => $composableBuilder(
    column: $table.approximateCount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get movedToId =>
      $composableBuilder(column: $table.movedToId, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Place?, String> get place =>
      $composableBuilder(column: $table.place, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Answer?, String> get doctorConfirmed =>
      $composableBuilder(
        column: $table.doctorConfirmed,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<Answer?, String> get responds =>
      $composableBuilder(column: $table.responds, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Answer?, String> get colourChange =>
      $composableBuilder(
        column: $table.colourChange,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<Answer?, String> get breathingPause =>
      $composableBuilder(
        column: $table.breathingPause,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<Answer?, String> get stridor =>
      $composableBuilder(column: $table.stridor, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Answer?, String> get swallowing =>
      $composableBuilder(
        column: $table.swallowing,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<Answer?, String> get backToUsual =>
      $composableBuilder(
        column: $table.backToUsual,
        builder: (column) => column,
      );

  $$ChildrenTableAnnotationComposer get childId {
    final $$ChildrenTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.childId,
      referencedTable: $db.children,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChildrenTableAnnotationComposer(
            $db: $db,
            $table: $db.children,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$EpisodesTableAnnotationComposer get continuesEpisodeId {
    final $$EpisodesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.continuesEpisodeId,
      referencedTable: $db.episodes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EpisodesTableAnnotationComposer(
            $db: $db,
            $table: $db.episodes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$EpisodesTableAnnotationComposer get joinedIntoId {
    final $$EpisodesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.joinedIntoId,
      referencedTable: $db.episodes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EpisodesTableAnnotationComposer(
            $db: $db,
            $table: $db.episodes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> episodeEventsRefs<T extends Object>(
    Expression<T> Function($$EpisodeEventsTableAnnotationComposer a) f,
  ) {
    final $$EpisodeEventsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.episodeEvents,
      getReferencedColumn: (t) => t.episodeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EpisodeEventsTableAnnotationComposer(
            $db: $db,
            $table: $db.episodeEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> episodePartsRefs<T extends Object>(
    Expression<T> Function($$EpisodePartsTableAnnotationComposer a) f,
  ) {
    final $$EpisodePartsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.episodeParts,
      getReferencedColumn: (t) => t.episodeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EpisodePartsTableAnnotationComposer(
            $db: $db,
            $table: $db.episodeParts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> aidGivenTableRefs<T extends Object>(
    Expression<T> Function($$AidGivenTableTableAnnotationComposer a) f,
  ) {
    final $$AidGivenTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.aidGivenTable,
      getReferencedColumn: (t) => t.episodeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AidGivenTableTableAnnotationComposer(
            $db: $db,
            $table: $db.aidGivenTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> observationsRefs<T extends Object>(
    Expression<T> Function($$ObservationsTableAnnotationComposer a) f,
  ) {
    final $$ObservationsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.observations,
      getReferencedColumn: (t) => t.episodeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ObservationsTableAnnotationComposer(
            $db: $db,
            $table: $db.observations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> attachmentsRefs<T extends Object>(
    Expression<T> Function($$AttachmentsTableAnnotationComposer a) f,
  ) {
    final $$AttachmentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.attachments,
      getReferencedColumn: (t) => t.episodeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AttachmentsTableAnnotationComposer(
            $db: $db,
            $table: $db.attachments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$EpisodesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $EpisodesTable,
          Episode,
          $$EpisodesTableFilterComposer,
          $$EpisodesTableOrderingComposer,
          $$EpisodesTableAnnotationComposer,
          $$EpisodesTableCreateCompanionBuilder,
          $$EpisodesTableUpdateCompanionBuilder,
          (Episode, $$EpisodesTableReferences),
          Episode,
          PrefetchHooks Function({
            bool childId,
            bool continuesEpisodeId,
            bool joinedIntoId,
            bool episodeEventsRefs,
            bool episodePartsRefs,
            bool aidGivenTableRefs,
            bool observationsRefs,
            bool attachmentsRefs,
          })
        > {
  $$EpisodesTableTableManager(_$AppDatabase db, $EpisodesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EpisodesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EpisodesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EpisodesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> childId = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<String> deviceId = const Value.absent(),
                Value<String?> author = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<DateTime> startedAt = const Value.absent(),
                Value<int> startedAtOffset = const Value.absent(),
                Value<StartPrecision> startPrecision = const Value.absent(),
                Value<DateTime?> endedAt = const Value.absent(),
                Value<int?> endedAtOffset = const Value.absent(),
                Value<EpisodeEnding?> ending = const Value.absent(),
                Value<EpisodeType> type = const Value.absent(),
                Value<Severity?> severity = const Value.absent(),
                Value<bool?> pain = const Value.absent(),
                Value<bool?> breathing = const Value.absent(),
                Value<Answer?> seizureOpinion = const Value.absent(),
                Value<AidEffect?> aidEffect = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<BeforeAnswer?> beforeAnswer = const Value.absent(),
                Value<EndPrecision?> endPrecision = const Value.absent(),
                Value<String?> ownType = const Value.absent(),
                Value<int?> approximateCount = const Value.absent(),
                Value<String?> continuesEpisodeId = const Value.absent(),
                Value<String?> joinedIntoId = const Value.absent(),
                Value<String?> movedToId = const Value.absent(),
                Value<Place?> place = const Value.absent(),
                Value<Answer?> doctorConfirmed = const Value.absent(),
                Value<Answer?> responds = const Value.absent(),
                Value<Answer?> colourChange = const Value.absent(),
                Value<Answer?> breathingPause = const Value.absent(),
                Value<Answer?> stridor = const Value.absent(),
                Value<Answer?> swallowing = const Value.absent(),
                Value<Answer?> backToUsual = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EpisodesCompanion(
                childId: childId,
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                deviceId: deviceId,
                author: author,
                deletedAt: deletedAt,
                startedAt: startedAt,
                startedAtOffset: startedAtOffset,
                startPrecision: startPrecision,
                endedAt: endedAt,
                endedAtOffset: endedAtOffset,
                ending: ending,
                type: type,
                severity: severity,
                pain: pain,
                breathing: breathing,
                seizureOpinion: seizureOpinion,
                aidEffect: aidEffect,
                note: note,
                beforeAnswer: beforeAnswer,
                endPrecision: endPrecision,
                ownType: ownType,
                approximateCount: approximateCount,
                continuesEpisodeId: continuesEpisodeId,
                joinedIntoId: joinedIntoId,
                movedToId: movedToId,
                place: place,
                doctorConfirmed: doctorConfirmed,
                responds: responds,
                colourChange: colourChange,
                breathingPause: breathingPause,
                stridor: stridor,
                swallowing: swallowing,
                backToUsual: backToUsual,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String childId,
                required String id,
                required DateTime createdAt,
                required DateTime updatedAt,
                required int revision,
                required String deviceId,
                Value<String?> author = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                required DateTime startedAt,
                required int startedAtOffset,
                required StartPrecision startPrecision,
                Value<DateTime?> endedAt = const Value.absent(),
                Value<int?> endedAtOffset = const Value.absent(),
                Value<EpisodeEnding?> ending = const Value.absent(),
                required EpisodeType type,
                Value<Severity?> severity = const Value.absent(),
                Value<bool?> pain = const Value.absent(),
                Value<bool?> breathing = const Value.absent(),
                Value<Answer?> seizureOpinion = const Value.absent(),
                Value<AidEffect?> aidEffect = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<BeforeAnswer?> beforeAnswer = const Value.absent(),
                Value<EndPrecision?> endPrecision = const Value.absent(),
                Value<String?> ownType = const Value.absent(),
                Value<int?> approximateCount = const Value.absent(),
                Value<String?> continuesEpisodeId = const Value.absent(),
                Value<String?> joinedIntoId = const Value.absent(),
                Value<String?> movedToId = const Value.absent(),
                Value<Place?> place = const Value.absent(),
                Value<Answer?> doctorConfirmed = const Value.absent(),
                Value<Answer?> responds = const Value.absent(),
                Value<Answer?> colourChange = const Value.absent(),
                Value<Answer?> breathingPause = const Value.absent(),
                Value<Answer?> stridor = const Value.absent(),
                Value<Answer?> swallowing = const Value.absent(),
                Value<Answer?> backToUsual = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EpisodesCompanion.insert(
                childId: childId,
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                deviceId: deviceId,
                author: author,
                deletedAt: deletedAt,
                startedAt: startedAt,
                startedAtOffset: startedAtOffset,
                startPrecision: startPrecision,
                endedAt: endedAt,
                endedAtOffset: endedAtOffset,
                ending: ending,
                type: type,
                severity: severity,
                pain: pain,
                breathing: breathing,
                seizureOpinion: seizureOpinion,
                aidEffect: aidEffect,
                note: note,
                beforeAnswer: beforeAnswer,
                endPrecision: endPrecision,
                ownType: ownType,
                approximateCount: approximateCount,
                continuesEpisodeId: continuesEpisodeId,
                joinedIntoId: joinedIntoId,
                movedToId: movedToId,
                place: place,
                doctorConfirmed: doctorConfirmed,
                responds: responds,
                colourChange: colourChange,
                breathingPause: breathingPause,
                stridor: stridor,
                swallowing: swallowing,
                backToUsual: backToUsual,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$EpisodesTable, Episode>(table),
                  $$EpisodesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                childId = false,
                continuesEpisodeId = false,
                joinedIntoId = false,
                episodeEventsRefs = false,
                episodePartsRefs = false,
                aidGivenTableRefs = false,
                observationsRefs = false,
                attachmentsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (episodeEventsRefs) db.episodeEvents,
                    if (episodePartsRefs) db.episodeParts,
                    if (aidGivenTableRefs) db.aidGivenTable,
                    if (observationsRefs) db.observations,
                    if (attachmentsRefs) db.attachments,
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
                        if (childId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.childId,
                            referencedTable: $$EpisodesTableReferences
                                ._childIdTable(db),
                            referencedColumn: $$EpisodesTableReferences
                                ._childIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (continuesEpisodeId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.continuesEpisodeId,
                            referencedTable: $$EpisodesTableReferences
                                ._continuesEpisodeIdTable(db),
                            referencedColumn: $$EpisodesTableReferences
                                ._continuesEpisodeIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (joinedIntoId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.joinedIntoId,
                            referencedTable: $$EpisodesTableReferences
                                ._joinedIntoIdTable(db),
                            referencedColumn: $$EpisodesTableReferences
                                ._joinedIntoIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (episodeEventsRefs)
                        await $_getPrefetchedDataByColumns<
                          Episode,
                          $EpisodesTable,
                          EpisodeEvent,
                          $EpisodeEventsTable
                        >(
                          currentTable: table,
                          referencedTable: $$EpisodesTableReferences
                              ._episodeEventsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$EpisodesTableReferences(
                                db,
                                table,
                                p0,
                              ).episodeEventsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'episode_id',
                          typedResults: items,
                        ),
                      if (episodePartsRefs)
                        await $_getPrefetchedDataByColumns<
                          Episode,
                          $EpisodesTable,
                          EpisodePart,
                          $EpisodePartsTable
                        >(
                          currentTable: table,
                          referencedTable: $$EpisodesTableReferences
                              ._episodePartsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$EpisodesTableReferences(
                                db,
                                table,
                                p0,
                              ).episodePartsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'episode_id',
                          typedResults: items,
                        ),
                      if (aidGivenTableRefs)
                        await $_getPrefetchedDataByColumns<
                          Episode,
                          $EpisodesTable,
                          AidGiven,
                          $AidGivenTableTable
                        >(
                          currentTable: table,
                          referencedTable: $$EpisodesTableReferences
                              ._aidGivenTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$EpisodesTableReferences(
                                db,
                                table,
                                p0,
                              ).aidGivenTableRefs,
                          currentColumn: 'id',
                          referencedColumn: 'episode_id',
                          typedResults: items,
                        ),
                      if (observationsRefs)
                        await $_getPrefetchedDataByColumns<
                          Episode,
                          $EpisodesTable,
                          Observation,
                          $ObservationsTable
                        >(
                          currentTable: table,
                          referencedTable: $$EpisodesTableReferences
                              ._observationsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$EpisodesTableReferences(
                                db,
                                table,
                                p0,
                              ).observationsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'episode_id',
                          typedResults: items,
                        ),
                      if (attachmentsRefs)
                        await $_getPrefetchedDataByColumns<
                          Episode,
                          $EpisodesTable,
                          Attachment,
                          $AttachmentsTable
                        >(
                          currentTable: table,
                          referencedTable: $$EpisodesTableReferences
                              ._attachmentsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$EpisodesTableReferences(
                                db,
                                table,
                                p0,
                              ).attachmentsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'episode_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$EpisodesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $EpisodesTable,
      Episode,
      $$EpisodesTableFilterComposer,
      $$EpisodesTableOrderingComposer,
      $$EpisodesTableAnnotationComposer,
      $$EpisodesTableCreateCompanionBuilder,
      $$EpisodesTableUpdateCompanionBuilder,
      (Episode, $$EpisodesTableReferences),
      Episode,
      PrefetchHooks Function({
        bool childId,
        bool continuesEpisodeId,
        bool joinedIntoId,
        bool episodeEventsRefs,
        bool episodePartsRefs,
        bool aidGivenTableRefs,
        bool observationsRefs,
        bool attachmentsRefs,
      })
    >;
typedef $$EpisodeEventsTableCreateCompanionBuilder =
    EpisodeEventsCompanion Function({
      required String childId,
      required String id,
      required DateTime createdAt,
      required DateTime updatedAt,
      required int revision,
      required String deviceId,
      Value<String?> author,
      Value<DateTime?> deletedAt,
      required String episodeId,
      required DateTime happenedAt,
      required int happenedAtOffset,
      required EpisodeEventType type,
      Value<String?> value,
      Value<int> rowid,
    });
typedef $$EpisodeEventsTableUpdateCompanionBuilder =
    EpisodeEventsCompanion Function({
      Value<String> childId,
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> revision,
      Value<String> deviceId,
      Value<String?> author,
      Value<DateTime?> deletedAt,
      Value<String> episodeId,
      Value<DateTime> happenedAt,
      Value<int> happenedAtOffset,
      Value<EpisodeEventType> type,
      Value<String?> value,
      Value<int> rowid,
    });

final class $$EpisodeEventsTableReferences
    extends BaseReferences<_$AppDatabase, $EpisodeEventsTable, EpisodeEvent> {
  $$EpisodeEventsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ChildrenTable _childIdTable(_$AppDatabase db) =>
      db.children.createAlias('episode_events__child_id__children__id');

  $$ChildrenTableProcessedTableManager get childId {
    final $_column = $_itemColumn<String>('child_id')!;

    final manager = $$ChildrenTableTableManager(
      $_db,
      $_db.children,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_childIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $EpisodesTable _episodeIdTable(_$AppDatabase db) =>
      db.episodes.createAlias('episode_events__episode_id__episodes__id');

  $$EpisodesTableProcessedTableManager get episodeId {
    final $_column = $_itemColumn<String>('episode_id')!;

    final manager = $$EpisodesTableTableManager(
      $_db,
      $_db.episodes,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_episodeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$EpisodeEventsTableFilterComposer
    extends Composer<_$AppDatabase, $EpisodeEventsTable> {
  $$EpisodeEventsTableFilterComposer({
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

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get createdAt =>
      $composableBuilder(
        column: $table.createdAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get updatedAt =>
      $composableBuilder(
        column: $table.updatedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get author => $composableBuilder(
    column: $table.author,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, int> get deletedAt =>
      $composableBuilder(
        column: $table.deletedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get happenedAt =>
      $composableBuilder(
        column: $table.happenedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get happenedAtOffset => $composableBuilder(
    column: $table.happenedAtOffset,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<EpisodeEventType, EpisodeEventType, String>
  get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );

  $$ChildrenTableFilterComposer get childId {
    final $$ChildrenTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.childId,
      referencedTable: $db.children,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChildrenTableFilterComposer(
            $db: $db,
            $table: $db.children,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$EpisodesTableFilterComposer get episodeId {
    final $$EpisodesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.episodeId,
      referencedTable: $db.episodes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EpisodesTableFilterComposer(
            $db: $db,
            $table: $db.episodes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EpisodeEventsTableOrderingComposer
    extends Composer<_$AppDatabase, $EpisodeEventsTable> {
  $$EpisodeEventsTableOrderingComposer({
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

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get author => $composableBuilder(
    column: $table.author,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get happenedAt => $composableBuilder(
    column: $table.happenedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get happenedAtOffset => $composableBuilder(
    column: $table.happenedAtOffset,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );

  $$ChildrenTableOrderingComposer get childId {
    final $$ChildrenTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.childId,
      referencedTable: $db.children,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChildrenTableOrderingComposer(
            $db: $db,
            $table: $db.children,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$EpisodesTableOrderingComposer get episodeId {
    final $$EpisodesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.episodeId,
      referencedTable: $db.episodes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EpisodesTableOrderingComposer(
            $db: $db,
            $table: $db.episodes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EpisodeEventsTableAnnotationComposer
    extends Composer<_$AppDatabase, $EpisodeEventsTable> {
  $$EpisodeEventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get revision =>
      $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  GeneratedColumn<String> get author =>
      $composableBuilder(column: $table.author, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime?, int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get happenedAt =>
      $composableBuilder(
        column: $table.happenedAt,
        builder: (column) => column,
      );

  GeneratedColumn<int> get happenedAtOffset => $composableBuilder(
    column: $table.happenedAtOffset,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<EpisodeEventType, String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);

  $$ChildrenTableAnnotationComposer get childId {
    final $$ChildrenTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.childId,
      referencedTable: $db.children,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChildrenTableAnnotationComposer(
            $db: $db,
            $table: $db.children,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$EpisodesTableAnnotationComposer get episodeId {
    final $$EpisodesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.episodeId,
      referencedTable: $db.episodes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EpisodesTableAnnotationComposer(
            $db: $db,
            $table: $db.episodes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EpisodeEventsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $EpisodeEventsTable,
          EpisodeEvent,
          $$EpisodeEventsTableFilterComposer,
          $$EpisodeEventsTableOrderingComposer,
          $$EpisodeEventsTableAnnotationComposer,
          $$EpisodeEventsTableCreateCompanionBuilder,
          $$EpisodeEventsTableUpdateCompanionBuilder,
          (EpisodeEvent, $$EpisodeEventsTableReferences),
          EpisodeEvent,
          PrefetchHooks Function({bool childId, bool episodeId})
        > {
  $$EpisodeEventsTableTableManager(_$AppDatabase db, $EpisodeEventsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EpisodeEventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EpisodeEventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EpisodeEventsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> childId = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<String> deviceId = const Value.absent(),
                Value<String?> author = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String> episodeId = const Value.absent(),
                Value<DateTime> happenedAt = const Value.absent(),
                Value<int> happenedAtOffset = const Value.absent(),
                Value<EpisodeEventType> type = const Value.absent(),
                Value<String?> value = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EpisodeEventsCompanion(
                childId: childId,
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                deviceId: deviceId,
                author: author,
                deletedAt: deletedAt,
                episodeId: episodeId,
                happenedAt: happenedAt,
                happenedAtOffset: happenedAtOffset,
                type: type,
                value: value,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String childId,
                required String id,
                required DateTime createdAt,
                required DateTime updatedAt,
                required int revision,
                required String deviceId,
                Value<String?> author = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                required String episodeId,
                required DateTime happenedAt,
                required int happenedAtOffset,
                required EpisodeEventType type,
                Value<String?> value = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EpisodeEventsCompanion.insert(
                childId: childId,
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                deviceId: deviceId,
                author: author,
                deletedAt: deletedAt,
                episodeId: episodeId,
                happenedAt: happenedAt,
                happenedAtOffset: happenedAtOffset,
                type: type,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$EpisodeEventsTable, EpisodeEvent>(table),
                  $$EpisodeEventsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({childId = false, episodeId = false}) {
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
                    if (childId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.childId,
                        referencedTable: $$EpisodeEventsTableReferences
                            ._childIdTable(db),
                        referencedColumn: $$EpisodeEventsTableReferences
                            ._childIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (episodeId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.episodeId,
                        referencedTable: $$EpisodeEventsTableReferences
                            ._episodeIdTable(db),
                        referencedColumn: $$EpisodeEventsTableReferences
                            ._episodeIdTable(db)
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

typedef $$EpisodeEventsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $EpisodeEventsTable,
      EpisodeEvent,
      $$EpisodeEventsTableFilterComposer,
      $$EpisodeEventsTableOrderingComposer,
      $$EpisodeEventsTableAnnotationComposer,
      $$EpisodeEventsTableCreateCompanionBuilder,
      $$EpisodeEventsTableUpdateCompanionBuilder,
      (EpisodeEvent, $$EpisodeEventsTableReferences),
      EpisodeEvent,
      PrefetchHooks Function({bool childId, bool episodeId})
    >;
typedef $$EpisodePartsTableCreateCompanionBuilder =
    EpisodePartsCompanion Function({
      required String childId,
      required String id,
      required DateTime createdAt,
      required DateTime updatedAt,
      required int revision,
      required String deviceId,
      Value<String?> author,
      Value<DateTime?> deletedAt,
      required String episodeId,
      required BodyPart part,
      Value<int> rowid,
    });
typedef $$EpisodePartsTableUpdateCompanionBuilder =
    EpisodePartsCompanion Function({
      Value<String> childId,
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> revision,
      Value<String> deviceId,
      Value<String?> author,
      Value<DateTime?> deletedAt,
      Value<String> episodeId,
      Value<BodyPart> part,
      Value<int> rowid,
    });

final class $$EpisodePartsTableReferences
    extends BaseReferences<_$AppDatabase, $EpisodePartsTable, EpisodePart> {
  $$EpisodePartsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ChildrenTable _childIdTable(_$AppDatabase db) =>
      db.children.createAlias('episode_parts__child_id__children__id');

  $$ChildrenTableProcessedTableManager get childId {
    final $_column = $_itemColumn<String>('child_id')!;

    final manager = $$ChildrenTableTableManager(
      $_db,
      $_db.children,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_childIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $EpisodesTable _episodeIdTable(_$AppDatabase db) =>
      db.episodes.createAlias('episode_parts__episode_id__episodes__id');

  $$EpisodesTableProcessedTableManager get episodeId {
    final $_column = $_itemColumn<String>('episode_id')!;

    final manager = $$EpisodesTableTableManager(
      $_db,
      $_db.episodes,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_episodeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$EpisodePartsTableFilterComposer
    extends Composer<_$AppDatabase, $EpisodePartsTable> {
  $$EpisodePartsTableFilterComposer({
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

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get createdAt =>
      $composableBuilder(
        column: $table.createdAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get updatedAt =>
      $composableBuilder(
        column: $table.updatedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get author => $composableBuilder(
    column: $table.author,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, int> get deletedAt =>
      $composableBuilder(
        column: $table.deletedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<BodyPart, BodyPart, String> get part =>
      $composableBuilder(
        column: $table.part,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  $$ChildrenTableFilterComposer get childId {
    final $$ChildrenTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.childId,
      referencedTable: $db.children,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChildrenTableFilterComposer(
            $db: $db,
            $table: $db.children,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$EpisodesTableFilterComposer get episodeId {
    final $$EpisodesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.episodeId,
      referencedTable: $db.episodes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EpisodesTableFilterComposer(
            $db: $db,
            $table: $db.episodes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EpisodePartsTableOrderingComposer
    extends Composer<_$AppDatabase, $EpisodePartsTable> {
  $$EpisodePartsTableOrderingComposer({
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

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get author => $composableBuilder(
    column: $table.author,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get part => $composableBuilder(
    column: $table.part,
    builder: (column) => ColumnOrderings(column),
  );

  $$ChildrenTableOrderingComposer get childId {
    final $$ChildrenTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.childId,
      referencedTable: $db.children,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChildrenTableOrderingComposer(
            $db: $db,
            $table: $db.children,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$EpisodesTableOrderingComposer get episodeId {
    final $$EpisodesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.episodeId,
      referencedTable: $db.episodes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EpisodesTableOrderingComposer(
            $db: $db,
            $table: $db.episodes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EpisodePartsTableAnnotationComposer
    extends Composer<_$AppDatabase, $EpisodePartsTable> {
  $$EpisodePartsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get revision =>
      $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  GeneratedColumn<String> get author =>
      $composableBuilder(column: $table.author, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime?, int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<BodyPart, String> get part =>
      $composableBuilder(column: $table.part, builder: (column) => column);

  $$ChildrenTableAnnotationComposer get childId {
    final $$ChildrenTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.childId,
      referencedTable: $db.children,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChildrenTableAnnotationComposer(
            $db: $db,
            $table: $db.children,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$EpisodesTableAnnotationComposer get episodeId {
    final $$EpisodesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.episodeId,
      referencedTable: $db.episodes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EpisodesTableAnnotationComposer(
            $db: $db,
            $table: $db.episodes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EpisodePartsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $EpisodePartsTable,
          EpisodePart,
          $$EpisodePartsTableFilterComposer,
          $$EpisodePartsTableOrderingComposer,
          $$EpisodePartsTableAnnotationComposer,
          $$EpisodePartsTableCreateCompanionBuilder,
          $$EpisodePartsTableUpdateCompanionBuilder,
          (EpisodePart, $$EpisodePartsTableReferences),
          EpisodePart,
          PrefetchHooks Function({bool childId, bool episodeId})
        > {
  $$EpisodePartsTableTableManager(_$AppDatabase db, $EpisodePartsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EpisodePartsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EpisodePartsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EpisodePartsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> childId = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<String> deviceId = const Value.absent(),
                Value<String?> author = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String> episodeId = const Value.absent(),
                Value<BodyPart> part = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EpisodePartsCompanion(
                childId: childId,
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                deviceId: deviceId,
                author: author,
                deletedAt: deletedAt,
                episodeId: episodeId,
                part: part,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String childId,
                required String id,
                required DateTime createdAt,
                required DateTime updatedAt,
                required int revision,
                required String deviceId,
                Value<String?> author = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                required String episodeId,
                required BodyPart part,
                Value<int> rowid = const Value.absent(),
              }) => EpisodePartsCompanion.insert(
                childId: childId,
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                deviceId: deviceId,
                author: author,
                deletedAt: deletedAt,
                episodeId: episodeId,
                part: part,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$EpisodePartsTable, EpisodePart>(table),
                  $$EpisodePartsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({childId = false, episodeId = false}) {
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
                    if (childId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.childId,
                        referencedTable: $$EpisodePartsTableReferences
                            ._childIdTable(db),
                        referencedColumn: $$EpisodePartsTableReferences
                            ._childIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (episodeId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.episodeId,
                        referencedTable: $$EpisodePartsTableReferences
                            ._episodeIdTable(db),
                        referencedColumn: $$EpisodePartsTableReferences
                            ._episodeIdTable(db)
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

typedef $$EpisodePartsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $EpisodePartsTable,
      EpisodePart,
      $$EpisodePartsTableFilterComposer,
      $$EpisodePartsTableOrderingComposer,
      $$EpisodePartsTableAnnotationComposer,
      $$EpisodePartsTableCreateCompanionBuilder,
      $$EpisodePartsTableUpdateCompanionBuilder,
      (EpisodePart, $$EpisodePartsTableReferences),
      EpisodePart,
      PrefetchHooks Function({bool childId, bool episodeId})
    >;
typedef $$PlanItemsTableCreateCompanionBuilder = PlanItemsCompanion Function({
  required String childId,
  required String id,
  required DateTime createdAt,
  required DateTime updatedAt,
  required int revision,
  required String deviceId,
  Value<String?> author,
  Value<DateTime?> deletedAt,
  required PlanRole role,
  required PlanCategory category,
  required String name,
  Value<String?> amount,
  Value<DoseUnit?> unit,
  Value<String?> concentration,
  Value<GivingRoute?> route,
  required List<ClockTime> times,
  Value<String?> whenToGive,
  Value<String?> repeatRule,
  Value<String?> prescribedBy,
  Value<String?> brandAndBatch,
  Value<CbdType?> cbdType,
  Value<FoodRule?> food,
  Value<String?> flow,
  Value<String?> minutes,
  Value<OxygenDevice?> oxygenDevice,
  Value<OxygenSource?> oxygenSource,
  required bool reminder,
  Value<Day?> startedOn,
  Value<Day?> endedOn,
  Value<String?> form,
  Value<double?> dropsPerMl,
  Value<Day?> expiresOn,
  Value<Map<ClockTime, String>?> amountsByTime,
  Value<Set<int>?> weekdays,
  Value<bool> doNotStopAbruptly,
  Value<String?> continuesId,
  Value<int> rowid,
});
typedef $$PlanItemsTableUpdateCompanionBuilder = PlanItemsCompanion Function({
  Value<String> childId,
  Value<String> id,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<int> revision,
  Value<String> deviceId,
  Value<String?> author,
  Value<DateTime?> deletedAt,
  Value<PlanRole> role,
  Value<PlanCategory> category,
  Value<String> name,
  Value<String?> amount,
  Value<DoseUnit?> unit,
  Value<String?> concentration,
  Value<GivingRoute?> route,
  Value<List<ClockTime>> times,
  Value<String?> whenToGive,
  Value<String?> repeatRule,
  Value<String?> prescribedBy,
  Value<String?> brandAndBatch,
  Value<CbdType?> cbdType,
  Value<FoodRule?> food,
  Value<String?> flow,
  Value<String?> minutes,
  Value<OxygenDevice?> oxygenDevice,
  Value<OxygenSource?> oxygenSource,
  Value<bool> reminder,
  Value<Day?> startedOn,
  Value<Day?> endedOn,
  Value<String?> form,
  Value<double?> dropsPerMl,
  Value<Day?> expiresOn,
  Value<Map<ClockTime, String>?> amountsByTime,
  Value<Set<int>?> weekdays,
  Value<bool> doNotStopAbruptly,
  Value<String?> continuesId,
  Value<int> rowid,
});

final class $$PlanItemsTableReferences
    extends BaseReferences<_$AppDatabase, $PlanItemsTable, PlanItem> {
  $$PlanItemsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ChildrenTable _childIdTable(_$AppDatabase db) =>
      db.children.createAlias('plan_items__child_id__children__id');

  $$ChildrenTableProcessedTableManager get childId {
    final $_column = $_itemColumn<String>('child_id')!;

    final manager = $$ChildrenTableTableManager(
      $_db,
      $_db.children,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_childIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$AidGivenTableTable, List<AidGiven>>
  _aidGivenTableRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.aidGivenTable,
    aliasName: 'plan_items__id__aid_given__plan_item_id',
  );

  $$AidGivenTableTableProcessedTableManager get aidGivenTableRefs {
    final manager = $$AidGivenTableTableTableManager(
      $_db,
      $_db.aidGivenTable,
    ).filter((f) => f.planItemId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_aidGivenTableRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PlanChangesTable, List<PlanChange>>
  _planChangesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.planChanges,
    aliasName: 'plan_items__id__plan_changes__plan_item_id',
  );

  $$PlanChangesTableProcessedTableManager get planChangesRefs {
    final manager = $$PlanChangesTableTableManager(
      $_db,
      $_db.planChanges,
    ).filter((f) => f.planItemId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_planChangesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$IntakesTable, List<Intake>> _intakesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.intakes,
    aliasName: 'plan_items__id__intakes__plan_item_id',
  );

  $$IntakesTableProcessedTableManager get intakesRefs {
    final manager = $$IntakesTableTableManager(
      $_db,
      $_db.intakes,
    ).filter((f) => f.planItemId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_intakesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ObservationsTable, List<Observation>>
  _observationsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.observations,
    aliasName: 'plan_items__id__observations__plan_item_id',
  );

  $$ObservationsTableProcessedTableManager get observationsRefs {
    final manager = $$ObservationsTableTableManager(
      $_db,
      $_db.observations,
    ).filter((f) => f.planItemId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_observationsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$AttachmentsTable, List<Attachment>>
  _attachmentsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.attachments,
    aliasName: 'plan_items__id__attachments__plan_item_id',
  );

  $$AttachmentsTableProcessedTableManager get attachmentsRefs {
    final manager = $$AttachmentsTableTableManager(
      $_db,
      $_db.attachments,
    ).filter((f) => f.planItemId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_attachmentsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$PlanItemsTableFilterComposer
    extends Composer<_$AppDatabase, $PlanItemsTable> {
  $$PlanItemsTableFilterComposer({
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

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get createdAt =>
      $composableBuilder(
        column: $table.createdAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get updatedAt =>
      $composableBuilder(
        column: $table.updatedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get author => $composableBuilder(
    column: $table.author,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, int> get deletedAt =>
      $composableBuilder(
        column: $table.deletedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<PlanRole, PlanRole, String> get role =>
      $composableBuilder(
        column: $table.role,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<PlanCategory, PlanCategory, String>
  get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DoseUnit?, DoseUnit, String> get unit =>
      $composableBuilder(
        column: $table.unit,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get concentration => $composableBuilder(
    column: $table.concentration,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<GivingRoute?, GivingRoute, String> get route =>
      $composableBuilder(
        column: $table.route,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<List<ClockTime>, List<ClockTime>, String>
  get times => $composableBuilder(
    column: $table.times,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get whenToGive => $composableBuilder(
    column: $table.whenToGive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get repeatRule => $composableBuilder(
    column: $table.repeatRule,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get prescribedBy => $composableBuilder(
    column: $table.prescribedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get brandAndBatch => $composableBuilder(
    column: $table.brandAndBatch,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<CbdType?, CbdType, String> get cbdType =>
      $composableBuilder(
        column: $table.cbdType,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<FoodRule?, FoodRule, String> get food =>
      $composableBuilder(
        column: $table.food,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get flow => $composableBuilder(
    column: $table.flow,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get minutes => $composableBuilder(
    column: $table.minutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<OxygenDevice?, OxygenDevice, String>
  get oxygenDevice => $composableBuilder(
    column: $table.oxygenDevice,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<OxygenSource?, OxygenSource, String>
  get oxygenSource => $composableBuilder(
    column: $table.oxygenSource,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<bool> get reminder => $composableBuilder(
    column: $table.reminder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Day?, Day, String> get startedOn =>
      $composableBuilder(
        column: $table.startedOn,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<Day?, Day, String> get endedOn =>
      $composableBuilder(
        column: $table.endedOn,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get form => $composableBuilder(
    column: $table.form,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get dropsPerMl => $composableBuilder(
    column: $table.dropsPerMl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Day?, Day, String> get expiresOn =>
      $composableBuilder(
        column: $table.expiresOn,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<
    Map<ClockTime, String>?,
    Map<ClockTime, String>,
    String
  >
  get amountsByTime => $composableBuilder(
    column: $table.amountsByTime,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<Set<int>?, Set<int>, String> get weekdays =>
      $composableBuilder(
        column: $table.weekdays,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<bool> get doNotStopAbruptly => $composableBuilder(
    column: $table.doNotStopAbruptly,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get continuesId => $composableBuilder(
    column: $table.continuesId,
    builder: (column) => ColumnFilters(column),
  );

  $$ChildrenTableFilterComposer get childId {
    final $$ChildrenTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.childId,
      referencedTable: $db.children,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChildrenTableFilterComposer(
            $db: $db,
            $table: $db.children,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> aidGivenTableRefs(
    Expression<bool> Function($$AidGivenTableTableFilterComposer f) f,
  ) {
    final $$AidGivenTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.aidGivenTable,
      getReferencedColumn: (t) => t.planItemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AidGivenTableTableFilterComposer(
            $db: $db,
            $table: $db.aidGivenTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> planChangesRefs(
    Expression<bool> Function($$PlanChangesTableFilterComposer f) f,
  ) {
    final $$PlanChangesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.planChanges,
      getReferencedColumn: (t) => t.planItemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlanChangesTableFilterComposer(
            $db: $db,
            $table: $db.planChanges,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> intakesRefs(
    Expression<bool> Function($$IntakesTableFilterComposer f) f,
  ) {
    final $$IntakesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.intakes,
      getReferencedColumn: (t) => t.planItemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IntakesTableFilterComposer(
            $db: $db,
            $table: $db.intakes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> observationsRefs(
    Expression<bool> Function($$ObservationsTableFilterComposer f) f,
  ) {
    final $$ObservationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.observations,
      getReferencedColumn: (t) => t.planItemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ObservationsTableFilterComposer(
            $db: $db,
            $table: $db.observations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> attachmentsRefs(
    Expression<bool> Function($$AttachmentsTableFilterComposer f) f,
  ) {
    final $$AttachmentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.attachments,
      getReferencedColumn: (t) => t.planItemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AttachmentsTableFilterComposer(
            $db: $db,
            $table: $db.attachments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PlanItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $PlanItemsTable> {
  $$PlanItemsTableOrderingComposer({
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

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get author => $composableBuilder(
    column: $table.author,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get concentration => $composableBuilder(
    column: $table.concentration,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get route => $composableBuilder(
    column: $table.route,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get times => $composableBuilder(
    column: $table.times,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get whenToGive => $composableBuilder(
    column: $table.whenToGive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get repeatRule => $composableBuilder(
    column: $table.repeatRule,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get prescribedBy => $composableBuilder(
    column: $table.prescribedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get brandAndBatch => $composableBuilder(
    column: $table.brandAndBatch,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cbdType => $composableBuilder(
    column: $table.cbdType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get food => $composableBuilder(
    column: $table.food,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get flow => $composableBuilder(
    column: $table.flow,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get minutes => $composableBuilder(
    column: $table.minutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get oxygenDevice => $composableBuilder(
    column: $table.oxygenDevice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get oxygenSource => $composableBuilder(
    column: $table.oxygenSource,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get reminder => $composableBuilder(
    column: $table.reminder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startedOn => $composableBuilder(
    column: $table.startedOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get endedOn => $composableBuilder(
    column: $table.endedOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get form => $composableBuilder(
    column: $table.form,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get dropsPerMl => $composableBuilder(
    column: $table.dropsPerMl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get expiresOn => $composableBuilder(
    column: $table.expiresOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get amountsByTime => $composableBuilder(
    column: $table.amountsByTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get weekdays => $composableBuilder(
    column: $table.weekdays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get doNotStopAbruptly => $composableBuilder(
    column: $table.doNotStopAbruptly,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get continuesId => $composableBuilder(
    column: $table.continuesId,
    builder: (column) => ColumnOrderings(column),
  );

  $$ChildrenTableOrderingComposer get childId {
    final $$ChildrenTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.childId,
      referencedTable: $db.children,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChildrenTableOrderingComposer(
            $db: $db,
            $table: $db.children,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlanItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PlanItemsTable> {
  $$PlanItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get revision =>
      $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  GeneratedColumn<String> get author =>
      $composableBuilder(column: $table.author, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime?, int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<PlanRole, String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumnWithTypeConverter<PlanCategory, String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DoseUnit?, String> get unit =>
      $composableBuilder(column: $table.unit, builder: (column) => column);

  GeneratedColumn<String> get concentration => $composableBuilder(
    column: $table.concentration,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<GivingRoute?, String> get route =>
      $composableBuilder(column: $table.route, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<ClockTime>, String> get times =>
      $composableBuilder(column: $table.times, builder: (column) => column);

  GeneratedColumn<String> get whenToGive => $composableBuilder(
    column: $table.whenToGive,
    builder: (column) => column,
  );

  GeneratedColumn<String> get repeatRule => $composableBuilder(
    column: $table.repeatRule,
    builder: (column) => column,
  );

  GeneratedColumn<String> get prescribedBy => $composableBuilder(
    column: $table.prescribedBy,
    builder: (column) => column,
  );

  GeneratedColumn<String> get brandAndBatch => $composableBuilder(
    column: $table.brandAndBatch,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<CbdType?, String> get cbdType =>
      $composableBuilder(column: $table.cbdType, builder: (column) => column);

  GeneratedColumnWithTypeConverter<FoodRule?, String> get food =>
      $composableBuilder(column: $table.food, builder: (column) => column);

  GeneratedColumn<String> get flow =>
      $composableBuilder(column: $table.flow, builder: (column) => column);

  GeneratedColumn<String> get minutes =>
      $composableBuilder(column: $table.minutes, builder: (column) => column);

  GeneratedColumnWithTypeConverter<OxygenDevice?, String> get oxygenDevice =>
      $composableBuilder(
        column: $table.oxygenDevice,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<OxygenSource?, String> get oxygenSource =>
      $composableBuilder(
        column: $table.oxygenSource,
        builder: (column) => column,
      );

  GeneratedColumn<bool> get reminder =>
      $composableBuilder(column: $table.reminder, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Day?, String> get startedOn =>
      $composableBuilder(column: $table.startedOn, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Day?, String> get endedOn =>
      $composableBuilder(column: $table.endedOn, builder: (column) => column);

  GeneratedColumn<String> get form =>
      $composableBuilder(column: $table.form, builder: (column) => column);

  GeneratedColumn<double> get dropsPerMl => $composableBuilder(
    column: $table.dropsPerMl,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<Day?, String> get expiresOn =>
      $composableBuilder(column: $table.expiresOn, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Map<ClockTime, String>?, String>
  get amountsByTime => $composableBuilder(
    column: $table.amountsByTime,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<Set<int>?, String> get weekdays =>
      $composableBuilder(column: $table.weekdays, builder: (column) => column);

  GeneratedColumn<bool> get doNotStopAbruptly => $composableBuilder(
    column: $table.doNotStopAbruptly,
    builder: (column) => column,
  );

  GeneratedColumn<String> get continuesId => $composableBuilder(
    column: $table.continuesId,
    builder: (column) => column,
  );

  $$ChildrenTableAnnotationComposer get childId {
    final $$ChildrenTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.childId,
      referencedTable: $db.children,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChildrenTableAnnotationComposer(
            $db: $db,
            $table: $db.children,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> aidGivenTableRefs<T extends Object>(
    Expression<T> Function($$AidGivenTableTableAnnotationComposer a) f,
  ) {
    final $$AidGivenTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.aidGivenTable,
      getReferencedColumn: (t) => t.planItemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AidGivenTableTableAnnotationComposer(
            $db: $db,
            $table: $db.aidGivenTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> planChangesRefs<T extends Object>(
    Expression<T> Function($$PlanChangesTableAnnotationComposer a) f,
  ) {
    final $$PlanChangesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.planChanges,
      getReferencedColumn: (t) => t.planItemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlanChangesTableAnnotationComposer(
            $db: $db,
            $table: $db.planChanges,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> intakesRefs<T extends Object>(
    Expression<T> Function($$IntakesTableAnnotationComposer a) f,
  ) {
    final $$IntakesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.intakes,
      getReferencedColumn: (t) => t.planItemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IntakesTableAnnotationComposer(
            $db: $db,
            $table: $db.intakes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> observationsRefs<T extends Object>(
    Expression<T> Function($$ObservationsTableAnnotationComposer a) f,
  ) {
    final $$ObservationsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.observations,
      getReferencedColumn: (t) => t.planItemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ObservationsTableAnnotationComposer(
            $db: $db,
            $table: $db.observations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> attachmentsRefs<T extends Object>(
    Expression<T> Function($$AttachmentsTableAnnotationComposer a) f,
  ) {
    final $$AttachmentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.attachments,
      getReferencedColumn: (t) => t.planItemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AttachmentsTableAnnotationComposer(
            $db: $db,
            $table: $db.attachments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PlanItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PlanItemsTable,
          PlanItem,
          $$PlanItemsTableFilterComposer,
          $$PlanItemsTableOrderingComposer,
          $$PlanItemsTableAnnotationComposer,
          $$PlanItemsTableCreateCompanionBuilder,
          $$PlanItemsTableUpdateCompanionBuilder,
          (PlanItem, $$PlanItemsTableReferences),
          PlanItem,
          PrefetchHooks Function({
            bool childId,
            bool aidGivenTableRefs,
            bool planChangesRefs,
            bool intakesRefs,
            bool observationsRefs,
            bool attachmentsRefs,
          })
        > {
  $$PlanItemsTableTableManager(_$AppDatabase db, $PlanItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlanItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlanItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlanItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> childId = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<String> deviceId = const Value.absent(),
                Value<String?> author = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<PlanRole> role = const Value.absent(),
                Value<PlanCategory> category = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> amount = const Value.absent(),
                Value<DoseUnit?> unit = const Value.absent(),
                Value<String?> concentration = const Value.absent(),
                Value<GivingRoute?> route = const Value.absent(),
                Value<List<ClockTime>> times = const Value.absent(),
                Value<String?> whenToGive = const Value.absent(),
                Value<String?> repeatRule = const Value.absent(),
                Value<String?> prescribedBy = const Value.absent(),
                Value<String?> brandAndBatch = const Value.absent(),
                Value<CbdType?> cbdType = const Value.absent(),
                Value<FoodRule?> food = const Value.absent(),
                Value<String?> flow = const Value.absent(),
                Value<String?> minutes = const Value.absent(),
                Value<OxygenDevice?> oxygenDevice = const Value.absent(),
                Value<OxygenSource?> oxygenSource = const Value.absent(),
                Value<bool> reminder = const Value.absent(),
                Value<Day?> startedOn = const Value.absent(),
                Value<Day?> endedOn = const Value.absent(),
                Value<String?> form = const Value.absent(),
                Value<double?> dropsPerMl = const Value.absent(),
                Value<Day?> expiresOn = const Value.absent(),
                Value<Map<ClockTime, String>?> amountsByTime =
                    const Value.absent(),
                Value<Set<int>?> weekdays = const Value.absent(),
                Value<bool> doNotStopAbruptly = const Value.absent(),
                Value<String?> continuesId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlanItemsCompanion(
                childId: childId,
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                deviceId: deviceId,
                author: author,
                deletedAt: deletedAt,
                role: role,
                category: category,
                name: name,
                amount: amount,
                unit: unit,
                concentration: concentration,
                route: route,
                times: times,
                whenToGive: whenToGive,
                repeatRule: repeatRule,
                prescribedBy: prescribedBy,
                brandAndBatch: brandAndBatch,
                cbdType: cbdType,
                food: food,
                flow: flow,
                minutes: minutes,
                oxygenDevice: oxygenDevice,
                oxygenSource: oxygenSource,
                reminder: reminder,
                startedOn: startedOn,
                endedOn: endedOn,
                form: form,
                dropsPerMl: dropsPerMl,
                expiresOn: expiresOn,
                amountsByTime: amountsByTime,
                weekdays: weekdays,
                doNotStopAbruptly: doNotStopAbruptly,
                continuesId: continuesId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String childId,
                required String id,
                required DateTime createdAt,
                required DateTime updatedAt,
                required int revision,
                required String deviceId,
                Value<String?> author = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                required PlanRole role,
                required PlanCategory category,
                required String name,
                Value<String?> amount = const Value.absent(),
                Value<DoseUnit?> unit = const Value.absent(),
                Value<String?> concentration = const Value.absent(),
                Value<GivingRoute?> route = const Value.absent(),
                required List<ClockTime> times,
                Value<String?> whenToGive = const Value.absent(),
                Value<String?> repeatRule = const Value.absent(),
                Value<String?> prescribedBy = const Value.absent(),
                Value<String?> brandAndBatch = const Value.absent(),
                Value<CbdType?> cbdType = const Value.absent(),
                Value<FoodRule?> food = const Value.absent(),
                Value<String?> flow = const Value.absent(),
                Value<String?> minutes = const Value.absent(),
                Value<OxygenDevice?> oxygenDevice = const Value.absent(),
                Value<OxygenSource?> oxygenSource = const Value.absent(),
                required bool reminder,
                Value<Day?> startedOn = const Value.absent(),
                Value<Day?> endedOn = const Value.absent(),
                Value<String?> form = const Value.absent(),
                Value<double?> dropsPerMl = const Value.absent(),
                Value<Day?> expiresOn = const Value.absent(),
                Value<Map<ClockTime, String>?> amountsByTime =
                    const Value.absent(),
                Value<Set<int>?> weekdays = const Value.absent(),
                Value<bool> doNotStopAbruptly = const Value.absent(),
                Value<String?> continuesId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlanItemsCompanion.insert(
                childId: childId,
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                deviceId: deviceId,
                author: author,
                deletedAt: deletedAt,
                role: role,
                category: category,
                name: name,
                amount: amount,
                unit: unit,
                concentration: concentration,
                route: route,
                times: times,
                whenToGive: whenToGive,
                repeatRule: repeatRule,
                prescribedBy: prescribedBy,
                brandAndBatch: brandAndBatch,
                cbdType: cbdType,
                food: food,
                flow: flow,
                minutes: minutes,
                oxygenDevice: oxygenDevice,
                oxygenSource: oxygenSource,
                reminder: reminder,
                startedOn: startedOn,
                endedOn: endedOn,
                form: form,
                dropsPerMl: dropsPerMl,
                expiresOn: expiresOn,
                amountsByTime: amountsByTime,
                weekdays: weekdays,
                doNotStopAbruptly: doNotStopAbruptly,
                continuesId: continuesId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PlanItemsTable, PlanItem>(table),
                  $$PlanItemsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                childId = false,
                aidGivenTableRefs = false,
                planChangesRefs = false,
                intakesRefs = false,
                observationsRefs = false,
                attachmentsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (aidGivenTableRefs) db.aidGivenTable,
                    if (planChangesRefs) db.planChanges,
                    if (intakesRefs) db.intakes,
                    if (observationsRefs) db.observations,
                    if (attachmentsRefs) db.attachments,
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
                        if (childId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.childId,
                            referencedTable: $$PlanItemsTableReferences
                                ._childIdTable(db),
                            referencedColumn: $$PlanItemsTableReferences
                                ._childIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (aidGivenTableRefs)
                        await $_getPrefetchedDataByColumns<
                          PlanItem,
                          $PlanItemsTable,
                          AidGiven,
                          $AidGivenTableTable
                        >(
                          currentTable: table,
                          referencedTable: $$PlanItemsTableReferences
                              ._aidGivenTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PlanItemsTableReferences(
                                db,
                                table,
                                p0,
                              ).aidGivenTableRefs,
                          currentColumn: 'id',
                          referencedColumn: 'plan_item_id',
                          typedResults: items,
                        ),
                      if (planChangesRefs)
                        await $_getPrefetchedDataByColumns<
                          PlanItem,
                          $PlanItemsTable,
                          PlanChange,
                          $PlanChangesTable
                        >(
                          currentTable: table,
                          referencedTable: $$PlanItemsTableReferences
                              ._planChangesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PlanItemsTableReferences(
                                db,
                                table,
                                p0,
                              ).planChangesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'plan_item_id',
                          typedResults: items,
                        ),
                      if (intakesRefs)
                        await $_getPrefetchedDataByColumns<
                          PlanItem,
                          $PlanItemsTable,
                          Intake,
                          $IntakesTable
                        >(
                          currentTable: table,
                          referencedTable: $$PlanItemsTableReferences
                              ._intakesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PlanItemsTableReferences(
                                db,
                                table,
                                p0,
                              ).intakesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'plan_item_id',
                          typedResults: items,
                        ),
                      if (observationsRefs)
                        await $_getPrefetchedDataByColumns<
                          PlanItem,
                          $PlanItemsTable,
                          Observation,
                          $ObservationsTable
                        >(
                          currentTable: table,
                          referencedTable: $$PlanItemsTableReferences
                              ._observationsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PlanItemsTableReferences(
                                db,
                                table,
                                p0,
                              ).observationsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'plan_item_id',
                          typedResults: items,
                        ),
                      if (attachmentsRefs)
                        await $_getPrefetchedDataByColumns<
                          PlanItem,
                          $PlanItemsTable,
                          Attachment,
                          $AttachmentsTable
                        >(
                          currentTable: table,
                          referencedTable: $$PlanItemsTableReferences
                              ._attachmentsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PlanItemsTableReferences(
                                db,
                                table,
                                p0,
                              ).attachmentsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'plan_item_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$PlanItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PlanItemsTable,
      PlanItem,
      $$PlanItemsTableFilterComposer,
      $$PlanItemsTableOrderingComposer,
      $$PlanItemsTableAnnotationComposer,
      $$PlanItemsTableCreateCompanionBuilder,
      $$PlanItemsTableUpdateCompanionBuilder,
      (PlanItem, $$PlanItemsTableReferences),
      PlanItem,
      PrefetchHooks Function({
        bool childId,
        bool aidGivenTableRefs,
        bool planChangesRefs,
        bool intakesRefs,
        bool observationsRefs,
        bool attachmentsRefs,
      })
    >;
typedef $$AidGivenTableTableCreateCompanionBuilder =
    AidGivenTableCompanion Function({
      required String childId,
      required String id,
      required DateTime createdAt,
      required DateTime updatedAt,
      required int revision,
      required String deviceId,
      Value<String?> author,
      Value<DateTime?> deletedAt,
      Value<String?> doseAmount,
      Value<DoseUnit?> doseUnit,
      Value<String?> doseConcentration,
      Value<String?> doseFlow,
      Value<String?> doseMinutes,
      Value<double?> doseDropsPerMl,
      required String episodeId,
      Value<String?> planItemId,
      Value<String?> freeText,
      Value<String?> actualAmount,
      required DateTime givenAt,
      required int givenAtOffset,
      Value<DateTime?> endedAt,
      Value<int?> endedAtOffset,
      Value<Tolerance?> tolerance,
      Value<String?> stopReason,
      Value<String?> afterEffects,
      Value<String?> productName,
      Value<PlanCategory?> productCategory,
      Value<int> rowid,
    });
typedef $$AidGivenTableTableUpdateCompanionBuilder =
    AidGivenTableCompanion Function({
      Value<String> childId,
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> revision,
      Value<String> deviceId,
      Value<String?> author,
      Value<DateTime?> deletedAt,
      Value<String?> doseAmount,
      Value<DoseUnit?> doseUnit,
      Value<String?> doseConcentration,
      Value<String?> doseFlow,
      Value<String?> doseMinutes,
      Value<double?> doseDropsPerMl,
      Value<String> episodeId,
      Value<String?> planItemId,
      Value<String?> freeText,
      Value<String?> actualAmount,
      Value<DateTime> givenAt,
      Value<int> givenAtOffset,
      Value<DateTime?> endedAt,
      Value<int?> endedAtOffset,
      Value<Tolerance?> tolerance,
      Value<String?> stopReason,
      Value<String?> afterEffects,
      Value<String?> productName,
      Value<PlanCategory?> productCategory,
      Value<int> rowid,
    });

final class $$AidGivenTableTableReferences
    extends BaseReferences<_$AppDatabase, $AidGivenTableTable, AidGiven> {
  $$AidGivenTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ChildrenTable _childIdTable(_$AppDatabase db) =>
      db.children.createAlias('aid_given__child_id__children__id');

  $$ChildrenTableProcessedTableManager get childId {
    final $_column = $_itemColumn<String>('child_id')!;

    final manager = $$ChildrenTableTableManager(
      $_db,
      $_db.children,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_childIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $EpisodesTable _episodeIdTable(_$AppDatabase db) =>
      db.episodes.createAlias('aid_given__episode_id__episodes__id');

  $$EpisodesTableProcessedTableManager get episodeId {
    final $_column = $_itemColumn<String>('episode_id')!;

    final manager = $$EpisodesTableTableManager(
      $_db,
      $_db.episodes,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_episodeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $PlanItemsTable _planItemIdTable(_$AppDatabase db) =>
      db.planItems.createAlias('aid_given__plan_item_id__plan_items__id');

  $$PlanItemsTableProcessedTableManager? get planItemId {
    final $_column = $_itemColumn<String>('plan_item_id');
    if ($_column == null) return null;
    final manager = $$PlanItemsTableTableManager(
      $_db,
      $_db.planItems,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_planItemIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$AidGivenTableTableFilterComposer
    extends Composer<_$AppDatabase, $AidGivenTableTable> {
  $$AidGivenTableTableFilterComposer({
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

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get createdAt =>
      $composableBuilder(
        column: $table.createdAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get updatedAt =>
      $composableBuilder(
        column: $table.updatedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get author => $composableBuilder(
    column: $table.author,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, int> get deletedAt =>
      $composableBuilder(
        column: $table.deletedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get doseAmount => $composableBuilder(
    column: $table.doseAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DoseUnit?, DoseUnit, String> get doseUnit =>
      $composableBuilder(
        column: $table.doseUnit,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get doseConcentration => $composableBuilder(
    column: $table.doseConcentration,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get doseFlow => $composableBuilder(
    column: $table.doseFlow,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get doseMinutes => $composableBuilder(
    column: $table.doseMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get doseDropsPerMl => $composableBuilder(
    column: $table.doseDropsPerMl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get freeText => $composableBuilder(
    column: $table.freeText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get actualAmount => $composableBuilder(
    column: $table.actualAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get givenAt =>
      $composableBuilder(
        column: $table.givenAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get givenAtOffset => $composableBuilder(
    column: $table.givenAtOffset,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, int> get endedAt =>
      $composableBuilder(
        column: $table.endedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get endedAtOffset => $composableBuilder(
    column: $table.endedAtOffset,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Tolerance?, Tolerance, String> get tolerance =>
      $composableBuilder(
        column: $table.tolerance,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get stopReason => $composableBuilder(
    column: $table.stopReason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get afterEffects => $composableBuilder(
    column: $table.afterEffects,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get productName => $composableBuilder(
    column: $table.productName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<PlanCategory?, PlanCategory, String>
  get productCategory => $composableBuilder(
    column: $table.productCategory,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  $$ChildrenTableFilterComposer get childId {
    final $$ChildrenTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.childId,
      referencedTable: $db.children,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChildrenTableFilterComposer(
            $db: $db,
            $table: $db.children,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$EpisodesTableFilterComposer get episodeId {
    final $$EpisodesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.episodeId,
      referencedTable: $db.episodes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EpisodesTableFilterComposer(
            $db: $db,
            $table: $db.episodes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PlanItemsTableFilterComposer get planItemId {
    final $$PlanItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.planItemId,
      referencedTable: $db.planItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlanItemsTableFilterComposer(
            $db: $db,
            $table: $db.planItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AidGivenTableTableOrderingComposer
    extends Composer<_$AppDatabase, $AidGivenTableTable> {
  $$AidGivenTableTableOrderingComposer({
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

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get author => $composableBuilder(
    column: $table.author,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get doseAmount => $composableBuilder(
    column: $table.doseAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get doseUnit => $composableBuilder(
    column: $table.doseUnit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get doseConcentration => $composableBuilder(
    column: $table.doseConcentration,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get doseFlow => $composableBuilder(
    column: $table.doseFlow,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get doseMinutes => $composableBuilder(
    column: $table.doseMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get doseDropsPerMl => $composableBuilder(
    column: $table.doseDropsPerMl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get freeText => $composableBuilder(
    column: $table.freeText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get actualAmount => $composableBuilder(
    column: $table.actualAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get givenAt => $composableBuilder(
    column: $table.givenAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get givenAtOffset => $composableBuilder(
    column: $table.givenAtOffset,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get endedAt => $composableBuilder(
    column: $table.endedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get endedAtOffset => $composableBuilder(
    column: $table.endedAtOffset,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tolerance => $composableBuilder(
    column: $table.tolerance,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get stopReason => $composableBuilder(
    column: $table.stopReason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get afterEffects => $composableBuilder(
    column: $table.afterEffects,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get productName => $composableBuilder(
    column: $table.productName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get productCategory => $composableBuilder(
    column: $table.productCategory,
    builder: (column) => ColumnOrderings(column),
  );

  $$ChildrenTableOrderingComposer get childId {
    final $$ChildrenTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.childId,
      referencedTable: $db.children,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChildrenTableOrderingComposer(
            $db: $db,
            $table: $db.children,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$EpisodesTableOrderingComposer get episodeId {
    final $$EpisodesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.episodeId,
      referencedTable: $db.episodes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EpisodesTableOrderingComposer(
            $db: $db,
            $table: $db.episodes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PlanItemsTableOrderingComposer get planItemId {
    final $$PlanItemsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.planItemId,
      referencedTable: $db.planItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlanItemsTableOrderingComposer(
            $db: $db,
            $table: $db.planItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AidGivenTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $AidGivenTableTable> {
  $$AidGivenTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get revision =>
      $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  GeneratedColumn<String> get author =>
      $composableBuilder(column: $table.author, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime?, int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get doseAmount => $composableBuilder(
    column: $table.doseAmount,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<DoseUnit?, String> get doseUnit =>
      $composableBuilder(column: $table.doseUnit, builder: (column) => column);

  GeneratedColumn<String> get doseConcentration => $composableBuilder(
    column: $table.doseConcentration,
    builder: (column) => column,
  );

  GeneratedColumn<String> get doseFlow =>
      $composableBuilder(column: $table.doseFlow, builder: (column) => column);

  GeneratedColumn<String> get doseMinutes => $composableBuilder(
    column: $table.doseMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<double> get doseDropsPerMl => $composableBuilder(
    column: $table.doseDropsPerMl,
    builder: (column) => column,
  );

  GeneratedColumn<String> get freeText =>
      $composableBuilder(column: $table.freeText, builder: (column) => column);

  GeneratedColumn<String> get actualAmount => $composableBuilder(
    column: $table.actualAmount,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<DateTime, int> get givenAt =>
      $composableBuilder(column: $table.givenAt, builder: (column) => column);

  GeneratedColumn<int> get givenAtOffset => $composableBuilder(
    column: $table.givenAtOffset,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<DateTime?, int> get endedAt =>
      $composableBuilder(column: $table.endedAt, builder: (column) => column);

  GeneratedColumn<int> get endedAtOffset => $composableBuilder(
    column: $table.endedAtOffset,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<Tolerance?, String> get tolerance =>
      $composableBuilder(column: $table.tolerance, builder: (column) => column);

  GeneratedColumn<String> get stopReason => $composableBuilder(
    column: $table.stopReason,
    builder: (column) => column,
  );

  GeneratedColumn<String> get afterEffects => $composableBuilder(
    column: $table.afterEffects,
    builder: (column) => column,
  );

  GeneratedColumn<String> get productName => $composableBuilder(
    column: $table.productName,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<PlanCategory?, String> get productCategory =>
      $composableBuilder(
        column: $table.productCategory,
        builder: (column) => column,
      );

  $$ChildrenTableAnnotationComposer get childId {
    final $$ChildrenTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.childId,
      referencedTable: $db.children,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChildrenTableAnnotationComposer(
            $db: $db,
            $table: $db.children,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$EpisodesTableAnnotationComposer get episodeId {
    final $$EpisodesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.episodeId,
      referencedTable: $db.episodes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EpisodesTableAnnotationComposer(
            $db: $db,
            $table: $db.episodes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PlanItemsTableAnnotationComposer get planItemId {
    final $$PlanItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.planItemId,
      referencedTable: $db.planItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlanItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.planItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AidGivenTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AidGivenTableTable,
          AidGiven,
          $$AidGivenTableTableFilterComposer,
          $$AidGivenTableTableOrderingComposer,
          $$AidGivenTableTableAnnotationComposer,
          $$AidGivenTableTableCreateCompanionBuilder,
          $$AidGivenTableTableUpdateCompanionBuilder,
          (AidGiven, $$AidGivenTableTableReferences),
          AidGiven,
          PrefetchHooks Function({
            bool childId,
            bool episodeId,
            bool planItemId,
          })
        > {
  $$AidGivenTableTableTableManager(_$AppDatabase db, $AidGivenTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AidGivenTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AidGivenTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AidGivenTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> childId = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<String> deviceId = const Value.absent(),
                Value<String?> author = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String?> doseAmount = const Value.absent(),
                Value<DoseUnit?> doseUnit = const Value.absent(),
                Value<String?> doseConcentration = const Value.absent(),
                Value<String?> doseFlow = const Value.absent(),
                Value<String?> doseMinutes = const Value.absent(),
                Value<double?> doseDropsPerMl = const Value.absent(),
                Value<String> episodeId = const Value.absent(),
                Value<String?> planItemId = const Value.absent(),
                Value<String?> freeText = const Value.absent(),
                Value<String?> actualAmount = const Value.absent(),
                Value<DateTime> givenAt = const Value.absent(),
                Value<int> givenAtOffset = const Value.absent(),
                Value<DateTime?> endedAt = const Value.absent(),
                Value<int?> endedAtOffset = const Value.absent(),
                Value<Tolerance?> tolerance = const Value.absent(),
                Value<String?> stopReason = const Value.absent(),
                Value<String?> afterEffects = const Value.absent(),
                Value<String?> productName = const Value.absent(),
                Value<PlanCategory?> productCategory = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AidGivenTableCompanion(
                childId: childId,
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                deviceId: deviceId,
                author: author,
                deletedAt: deletedAt,
                doseAmount: doseAmount,
                doseUnit: doseUnit,
                doseConcentration: doseConcentration,
                doseFlow: doseFlow,
                doseMinutes: doseMinutes,
                doseDropsPerMl: doseDropsPerMl,
                episodeId: episodeId,
                planItemId: planItemId,
                freeText: freeText,
                actualAmount: actualAmount,
                givenAt: givenAt,
                givenAtOffset: givenAtOffset,
                endedAt: endedAt,
                endedAtOffset: endedAtOffset,
                tolerance: tolerance,
                stopReason: stopReason,
                afterEffects: afterEffects,
                productName: productName,
                productCategory: productCategory,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String childId,
                required String id,
                required DateTime createdAt,
                required DateTime updatedAt,
                required int revision,
                required String deviceId,
                Value<String?> author = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String?> doseAmount = const Value.absent(),
                Value<DoseUnit?> doseUnit = const Value.absent(),
                Value<String?> doseConcentration = const Value.absent(),
                Value<String?> doseFlow = const Value.absent(),
                Value<String?> doseMinutes = const Value.absent(),
                Value<double?> doseDropsPerMl = const Value.absent(),
                required String episodeId,
                Value<String?> planItemId = const Value.absent(),
                Value<String?> freeText = const Value.absent(),
                Value<String?> actualAmount = const Value.absent(),
                required DateTime givenAt,
                required int givenAtOffset,
                Value<DateTime?> endedAt = const Value.absent(),
                Value<int?> endedAtOffset = const Value.absent(),
                Value<Tolerance?> tolerance = const Value.absent(),
                Value<String?> stopReason = const Value.absent(),
                Value<String?> afterEffects = const Value.absent(),
                Value<String?> productName = const Value.absent(),
                Value<PlanCategory?> productCategory = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AidGivenTableCompanion.insert(
                childId: childId,
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                deviceId: deviceId,
                author: author,
                deletedAt: deletedAt,
                doseAmount: doseAmount,
                doseUnit: doseUnit,
                doseConcentration: doseConcentration,
                doseFlow: doseFlow,
                doseMinutes: doseMinutes,
                doseDropsPerMl: doseDropsPerMl,
                episodeId: episodeId,
                planItemId: planItemId,
                freeText: freeText,
                actualAmount: actualAmount,
                givenAt: givenAt,
                givenAtOffset: givenAtOffset,
                endedAt: endedAt,
                endedAtOffset: endedAtOffset,
                tolerance: tolerance,
                stopReason: stopReason,
                afterEffects: afterEffects,
                productName: productName,
                productCategory: productCategory,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AidGivenTableTable, AidGiven>(table),
                  $$AidGivenTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({childId = false, episodeId = false, planItemId = false}) {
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
                        if (childId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.childId,
                            referencedTable: $$AidGivenTableTableReferences
                                ._childIdTable(db),
                            referencedColumn: $$AidGivenTableTableReferences
                                ._childIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (episodeId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.episodeId,
                            referencedTable: $$AidGivenTableTableReferences
                                ._episodeIdTable(db),
                            referencedColumn: $$AidGivenTableTableReferences
                                ._episodeIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (planItemId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.planItemId,
                            referencedTable: $$AidGivenTableTableReferences
                                ._planItemIdTable(db),
                            referencedColumn: $$AidGivenTableTableReferences
                                ._planItemIdTable(db)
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

typedef $$AidGivenTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AidGivenTableTable,
      AidGiven,
      $$AidGivenTableTableFilterComposer,
      $$AidGivenTableTableOrderingComposer,
      $$AidGivenTableTableAnnotationComposer,
      $$AidGivenTableTableCreateCompanionBuilder,
      $$AidGivenTableTableUpdateCompanionBuilder,
      (AidGiven, $$AidGivenTableTableReferences),
      AidGiven,
      PrefetchHooks Function({bool childId, bool episodeId, bool planItemId})
    >;
typedef $$DayEntriesTableCreateCompanionBuilder = DayEntriesCompanion Function({
  required String childId,
  required String id,
  required DateTime createdAt,
  required DateTime updatedAt,
  required int revision,
  required String deviceId,
  Value<String?> author,
  Value<DateTime?> deletedAt,
  required Day day,
  Value<EpisodeDayStatus?> episodeStatus,
  Value<OverallState?> overall,
  Value<UsualLevel?> walking,
  Value<UsualLevel?> speech,
  Value<UsualLevel?> eating,
  Value<UsualLevel?> mood,
  Value<double?> sleepHours,
  Value<int?> awakenings,
  Value<String?> note,
  Value<StateGrade?> fatigue,
  Value<int?> falls,
  Value<int?> choking,
  Value<Answer?> bowelMovement,
  Value<Answer?> vomiting,
  Value<StateGrade?> pain,
  Value<Map<String, EpisodeDayStatus>?> statusDecision,
  Value<int> rowid,
});
typedef $$DayEntriesTableUpdateCompanionBuilder = DayEntriesCompanion Function({
  Value<String> childId,
  Value<String> id,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<int> revision,
  Value<String> deviceId,
  Value<String?> author,
  Value<DateTime?> deletedAt,
  Value<Day> day,
  Value<EpisodeDayStatus?> episodeStatus,
  Value<OverallState?> overall,
  Value<UsualLevel?> walking,
  Value<UsualLevel?> speech,
  Value<UsualLevel?> eating,
  Value<UsualLevel?> mood,
  Value<double?> sleepHours,
  Value<int?> awakenings,
  Value<String?> note,
  Value<StateGrade?> fatigue,
  Value<int?> falls,
  Value<int?> choking,
  Value<Answer?> bowelMovement,
  Value<Answer?> vomiting,
  Value<StateGrade?> pain,
  Value<Map<String, EpisodeDayStatus>?> statusDecision,
  Value<int> rowid,
});

final class $$DayEntriesTableReferences
    extends BaseReferences<_$AppDatabase, $DayEntriesTable, DayEntry> {
  $$DayEntriesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ChildrenTable _childIdTable(_$AppDatabase db) =>
      db.children.createAlias('day_entries__child_id__children__id');

  $$ChildrenTableProcessedTableManager get childId {
    final $_column = $_itemColumn<String>('child_id')!;

    final manager = $$ChildrenTableTableManager(
      $_db,
      $_db.children,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_childIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$DayEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $DayEntriesTable> {
  $$DayEntriesTableFilterComposer({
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

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get createdAt =>
      $composableBuilder(
        column: $table.createdAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get updatedAt =>
      $composableBuilder(
        column: $table.updatedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get author => $composableBuilder(
    column: $table.author,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, int> get deletedAt =>
      $composableBuilder(
        column: $table.deletedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<Day, Day, String> get day =>
      $composableBuilder(
        column: $table.day,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<EpisodeDayStatus?, EpisodeDayStatus, String>
  get episodeStatus => $composableBuilder(
    column: $table.episodeStatus,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<OverallState?, OverallState, String>
  get overall => $composableBuilder(
    column: $table.overall,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<UsualLevel?, UsualLevel, String> get walking =>
      $composableBuilder(
        column: $table.walking,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<UsualLevel?, UsualLevel, String> get speech =>
      $composableBuilder(
        column: $table.speech,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<UsualLevel?, UsualLevel, String> get eating =>
      $composableBuilder(
        column: $table.eating,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<UsualLevel?, UsualLevel, String> get mood =>
      $composableBuilder(
        column: $table.mood,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<double> get sleepHours => $composableBuilder(
    column: $table.sleepHours,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get awakenings => $composableBuilder(
    column: $table.awakenings,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<StateGrade?, StateGrade, String> get fatigue =>
      $composableBuilder(
        column: $table.fatigue,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get falls => $composableBuilder(
    column: $table.falls,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get choking => $composableBuilder(
    column: $table.choking,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Answer?, Answer, String> get bowelMovement =>
      $composableBuilder(
        column: $table.bowelMovement,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<Answer?, Answer, String> get vomiting =>
      $composableBuilder(
        column: $table.vomiting,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<StateGrade?, StateGrade, String> get pain =>
      $composableBuilder(
        column: $table.pain,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<
    Map<String, EpisodeDayStatus>?,
    Map<String, EpisodeDayStatus>,
    String
  >
  get statusDecision => $composableBuilder(
    column: $table.statusDecision,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  $$ChildrenTableFilterComposer get childId {
    final $$ChildrenTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.childId,
      referencedTable: $db.children,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChildrenTableFilterComposer(
            $db: $db,
            $table: $db.children,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DayEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $DayEntriesTable> {
  $$DayEntriesTableOrderingComposer({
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

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get author => $composableBuilder(
    column: $table.author,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get episodeStatus => $composableBuilder(
    column: $table.episodeStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get overall => $composableBuilder(
    column: $table.overall,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get walking => $composableBuilder(
    column: $table.walking,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get speech => $composableBuilder(
    column: $table.speech,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get eating => $composableBuilder(
    column: $table.eating,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mood => $composableBuilder(
    column: $table.mood,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get sleepHours => $composableBuilder(
    column: $table.sleepHours,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get awakenings => $composableBuilder(
    column: $table.awakenings,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fatigue => $composableBuilder(
    column: $table.fatigue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get falls => $composableBuilder(
    column: $table.falls,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get choking => $composableBuilder(
    column: $table.choking,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bowelMovement => $composableBuilder(
    column: $table.bowelMovement,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get vomiting => $composableBuilder(
    column: $table.vomiting,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pain => $composableBuilder(
    column: $table.pain,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get statusDecision => $composableBuilder(
    column: $table.statusDecision,
    builder: (column) => ColumnOrderings(column),
  );

  $$ChildrenTableOrderingComposer get childId {
    final $$ChildrenTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.childId,
      referencedTable: $db.children,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChildrenTableOrderingComposer(
            $db: $db,
            $table: $db.children,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DayEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $DayEntriesTable> {
  $$DayEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get revision =>
      $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  GeneratedColumn<String> get author =>
      $composableBuilder(column: $table.author, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime?, int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Day, String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumnWithTypeConverter<EpisodeDayStatus?, String>
  get episodeStatus => $composableBuilder(
    column: $table.episodeStatus,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<OverallState?, String> get overall =>
      $composableBuilder(column: $table.overall, builder: (column) => column);

  GeneratedColumnWithTypeConverter<UsualLevel?, String> get walking =>
      $composableBuilder(column: $table.walking, builder: (column) => column);

  GeneratedColumnWithTypeConverter<UsualLevel?, String> get speech =>
      $composableBuilder(column: $table.speech, builder: (column) => column);

  GeneratedColumnWithTypeConverter<UsualLevel?, String> get eating =>
      $composableBuilder(column: $table.eating, builder: (column) => column);

  GeneratedColumnWithTypeConverter<UsualLevel?, String> get mood =>
      $composableBuilder(column: $table.mood, builder: (column) => column);

  GeneratedColumn<double> get sleepHours => $composableBuilder(
    column: $table.sleepHours,
    builder: (column) => column,
  );

  GeneratedColumn<int> get awakenings => $composableBuilder(
    column: $table.awakenings,
    builder: (column) => column,
  );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumnWithTypeConverter<StateGrade?, String> get fatigue =>
      $composableBuilder(column: $table.fatigue, builder: (column) => column);

  GeneratedColumn<int> get falls =>
      $composableBuilder(column: $table.falls, builder: (column) => column);

  GeneratedColumn<int> get choking =>
      $composableBuilder(column: $table.choking, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Answer?, String> get bowelMovement =>
      $composableBuilder(
        column: $table.bowelMovement,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<Answer?, String> get vomiting =>
      $composableBuilder(column: $table.vomiting, builder: (column) => column);

  GeneratedColumnWithTypeConverter<StateGrade?, String> get pain =>
      $composableBuilder(column: $table.pain, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Map<String, EpisodeDayStatus>?, String>
  get statusDecision => $composableBuilder(
    column: $table.statusDecision,
    builder: (column) => column,
  );

  $$ChildrenTableAnnotationComposer get childId {
    final $$ChildrenTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.childId,
      referencedTable: $db.children,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChildrenTableAnnotationComposer(
            $db: $db,
            $table: $db.children,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DayEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DayEntriesTable,
          DayEntry,
          $$DayEntriesTableFilterComposer,
          $$DayEntriesTableOrderingComposer,
          $$DayEntriesTableAnnotationComposer,
          $$DayEntriesTableCreateCompanionBuilder,
          $$DayEntriesTableUpdateCompanionBuilder,
          (DayEntry, $$DayEntriesTableReferences),
          DayEntry,
          PrefetchHooks Function({bool childId})
        > {
  $$DayEntriesTableTableManager(_$AppDatabase db, $DayEntriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DayEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DayEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DayEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> childId = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<String> deviceId = const Value.absent(),
                Value<String?> author = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<Day> day = const Value.absent(),
                Value<EpisodeDayStatus?> episodeStatus = const Value.absent(),
                Value<OverallState?> overall = const Value.absent(),
                Value<UsualLevel?> walking = const Value.absent(),
                Value<UsualLevel?> speech = const Value.absent(),
                Value<UsualLevel?> eating = const Value.absent(),
                Value<UsualLevel?> mood = const Value.absent(),
                Value<double?> sleepHours = const Value.absent(),
                Value<int?> awakenings = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<StateGrade?> fatigue = const Value.absent(),
                Value<int?> falls = const Value.absent(),
                Value<int?> choking = const Value.absent(),
                Value<Answer?> bowelMovement = const Value.absent(),
                Value<Answer?> vomiting = const Value.absent(),
                Value<StateGrade?> pain = const Value.absent(),
                Value<Map<String, EpisodeDayStatus>?> statusDecision =
                    const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DayEntriesCompanion(
                childId: childId,
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                deviceId: deviceId,
                author: author,
                deletedAt: deletedAt,
                day: day,
                episodeStatus: episodeStatus,
                overall: overall,
                walking: walking,
                speech: speech,
                eating: eating,
                mood: mood,
                sleepHours: sleepHours,
                awakenings: awakenings,
                note: note,
                fatigue: fatigue,
                falls: falls,
                choking: choking,
                bowelMovement: bowelMovement,
                vomiting: vomiting,
                pain: pain,
                statusDecision: statusDecision,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String childId,
                required String id,
                required DateTime createdAt,
                required DateTime updatedAt,
                required int revision,
                required String deviceId,
                Value<String?> author = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                required Day day,
                Value<EpisodeDayStatus?> episodeStatus = const Value.absent(),
                Value<OverallState?> overall = const Value.absent(),
                Value<UsualLevel?> walking = const Value.absent(),
                Value<UsualLevel?> speech = const Value.absent(),
                Value<UsualLevel?> eating = const Value.absent(),
                Value<UsualLevel?> mood = const Value.absent(),
                Value<double?> sleepHours = const Value.absent(),
                Value<int?> awakenings = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<StateGrade?> fatigue = const Value.absent(),
                Value<int?> falls = const Value.absent(),
                Value<int?> choking = const Value.absent(),
                Value<Answer?> bowelMovement = const Value.absent(),
                Value<Answer?> vomiting = const Value.absent(),
                Value<StateGrade?> pain = const Value.absent(),
                Value<Map<String, EpisodeDayStatus>?> statusDecision =
                    const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DayEntriesCompanion.insert(
                childId: childId,
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                deviceId: deviceId,
                author: author,
                deletedAt: deletedAt,
                day: day,
                episodeStatus: episodeStatus,
                overall: overall,
                walking: walking,
                speech: speech,
                eating: eating,
                mood: mood,
                sleepHours: sleepHours,
                awakenings: awakenings,
                note: note,
                fatigue: fatigue,
                falls: falls,
                choking: choking,
                bowelMovement: bowelMovement,
                vomiting: vomiting,
                pain: pain,
                statusDecision: statusDecision,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DayEntriesTable, DayEntry>(table),
                  $$DayEntriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({childId = false}) {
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
                    if (childId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.childId,
                        referencedTable: $$DayEntriesTableReferences
                            ._childIdTable(db),
                        referencedColumn: $$DayEntriesTableReferences
                            ._childIdTable(db)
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

typedef $$DayEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DayEntriesTable,
      DayEntry,
      $$DayEntriesTableFilterComposer,
      $$DayEntriesTableOrderingComposer,
      $$DayEntriesTableAnnotationComposer,
      $$DayEntriesTableCreateCompanionBuilder,
      $$DayEntriesTableUpdateCompanionBuilder,
      (DayEntry, $$DayEntriesTableReferences),
      DayEntry,
      PrefetchHooks Function({bool childId})
    >;
typedef $$DayStatesTableCreateCompanionBuilder = DayStatesCompanion Function({
  required String childId,
  required String id,
  required DateTime createdAt,
  required DateTime updatedAt,
  required int revision,
  required String deviceId,
  Value<String?> author,
  Value<DateTime?> deletedAt,
  required Day day,
  required StateKind kind,
  required StateGrade grade,
  required Set<BodyPart> parts,
  required Set<DayPart> dayParts,
  Value<int> rowid,
});
typedef $$DayStatesTableUpdateCompanionBuilder = DayStatesCompanion Function({
  Value<String> childId,
  Value<String> id,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<int> revision,
  Value<String> deviceId,
  Value<String?> author,
  Value<DateTime?> deletedAt,
  Value<Day> day,
  Value<StateKind> kind,
  Value<StateGrade> grade,
  Value<Set<BodyPart>> parts,
  Value<Set<DayPart>> dayParts,
  Value<int> rowid,
});

final class $$DayStatesTableReferences
    extends BaseReferences<_$AppDatabase, $DayStatesTable, DayState> {
  $$DayStatesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ChildrenTable _childIdTable(_$AppDatabase db) =>
      db.children.createAlias('day_states__child_id__children__id');

  $$ChildrenTableProcessedTableManager get childId {
    final $_column = $_itemColumn<String>('child_id')!;

    final manager = $$ChildrenTableTableManager(
      $_db,
      $_db.children,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_childIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$DayStatesTableFilterComposer
    extends Composer<_$AppDatabase, $DayStatesTable> {
  $$DayStatesTableFilterComposer({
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

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get createdAt =>
      $composableBuilder(
        column: $table.createdAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get updatedAt =>
      $composableBuilder(
        column: $table.updatedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get author => $composableBuilder(
    column: $table.author,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, int> get deletedAt =>
      $composableBuilder(
        column: $table.deletedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<Day, Day, String> get day =>
      $composableBuilder(
        column: $table.day,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<StateKind, StateKind, String> get kind =>
      $composableBuilder(
        column: $table.kind,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<StateGrade, StateGrade, String> get grade =>
      $composableBuilder(
        column: $table.grade,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<Set<BodyPart>, Set<BodyPart>, String>
  get parts => $composableBuilder(
    column: $table.parts,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<Set<DayPart>, Set<DayPart>, String>
  get dayParts => $composableBuilder(
    column: $table.dayParts,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  $$ChildrenTableFilterComposer get childId {
    final $$ChildrenTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.childId,
      referencedTable: $db.children,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChildrenTableFilterComposer(
            $db: $db,
            $table: $db.children,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DayStatesTableOrderingComposer
    extends Composer<_$AppDatabase, $DayStatesTable> {
  $$DayStatesTableOrderingComposer({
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

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get author => $composableBuilder(
    column: $table.author,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get grade => $composableBuilder(
    column: $table.grade,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get parts => $composableBuilder(
    column: $table.parts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dayParts => $composableBuilder(
    column: $table.dayParts,
    builder: (column) => ColumnOrderings(column),
  );

  $$ChildrenTableOrderingComposer get childId {
    final $$ChildrenTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.childId,
      referencedTable: $db.children,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChildrenTableOrderingComposer(
            $db: $db,
            $table: $db.children,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DayStatesTableAnnotationComposer
    extends Composer<_$AppDatabase, $DayStatesTable> {
  $$DayStatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get revision =>
      $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  GeneratedColumn<String> get author =>
      $composableBuilder(column: $table.author, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime?, int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Day, String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumnWithTypeConverter<StateKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumnWithTypeConverter<StateGrade, String> get grade =>
      $composableBuilder(column: $table.grade, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Set<BodyPart>, String> get parts =>
      $composableBuilder(column: $table.parts, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Set<DayPart>, String> get dayParts =>
      $composableBuilder(column: $table.dayParts, builder: (column) => column);

  $$ChildrenTableAnnotationComposer get childId {
    final $$ChildrenTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.childId,
      referencedTable: $db.children,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChildrenTableAnnotationComposer(
            $db: $db,
            $table: $db.children,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DayStatesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DayStatesTable,
          DayState,
          $$DayStatesTableFilterComposer,
          $$DayStatesTableOrderingComposer,
          $$DayStatesTableAnnotationComposer,
          $$DayStatesTableCreateCompanionBuilder,
          $$DayStatesTableUpdateCompanionBuilder,
          (DayState, $$DayStatesTableReferences),
          DayState,
          PrefetchHooks Function({bool childId})
        > {
  $$DayStatesTableTableManager(_$AppDatabase db, $DayStatesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DayStatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DayStatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DayStatesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> childId = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<String> deviceId = const Value.absent(),
                Value<String?> author = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<Day> day = const Value.absent(),
                Value<StateKind> kind = const Value.absent(),
                Value<StateGrade> grade = const Value.absent(),
                Value<Set<BodyPart>> parts = const Value.absent(),
                Value<Set<DayPart>> dayParts = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DayStatesCompanion(
                childId: childId,
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                deviceId: deviceId,
                author: author,
                deletedAt: deletedAt,
                day: day,
                kind: kind,
                grade: grade,
                parts: parts,
                dayParts: dayParts,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String childId,
                required String id,
                required DateTime createdAt,
                required DateTime updatedAt,
                required int revision,
                required String deviceId,
                Value<String?> author = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                required Day day,
                required StateKind kind,
                required StateGrade grade,
                required Set<BodyPart> parts,
                required Set<DayPart> dayParts,
                Value<int> rowid = const Value.absent(),
              }) => DayStatesCompanion.insert(
                childId: childId,
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                deviceId: deviceId,
                author: author,
                deletedAt: deletedAt,
                day: day,
                kind: kind,
                grade: grade,
                parts: parts,
                dayParts: dayParts,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DayStatesTable, DayState>(table),
                  $$DayStatesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({childId = false}) {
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
                    if (childId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.childId,
                        referencedTable: $$DayStatesTableReferences
                            ._childIdTable(db),
                        referencedColumn: $$DayStatesTableReferences
                            ._childIdTable(db)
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

typedef $$DayStatesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DayStatesTable,
      DayState,
      $$DayStatesTableFilterComposer,
      $$DayStatesTableOrderingComposer,
      $$DayStatesTableAnnotationComposer,
      $$DayStatesTableCreateCompanionBuilder,
      $$DayStatesTableUpdateCompanionBuilder,
      (DayState, $$DayStatesTableReferences),
      DayState,
      PrefetchHooks Function({bool childId})
    >;
typedef $$ExposuresTableCreateCompanionBuilder = ExposuresCompanion Function({
  required String childId,
  required String id,
  required DateTime createdAt,
  required DateTime updatedAt,
  required int revision,
  required String deviceId,
  Value<String?> author,
  Value<DateTime?> deletedAt,
  required Day day,
  required String factor,
  Value<ClockTime?> time,
  Value<int> rowid,
});
typedef $$ExposuresTableUpdateCompanionBuilder = ExposuresCompanion Function({
  Value<String> childId,
  Value<String> id,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<int> revision,
  Value<String> deviceId,
  Value<String?> author,
  Value<DateTime?> deletedAt,
  Value<Day> day,
  Value<String> factor,
  Value<ClockTime?> time,
  Value<int> rowid,
});

final class $$ExposuresTableReferences
    extends BaseReferences<_$AppDatabase, $ExposuresTable, Exposure> {
  $$ExposuresTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ChildrenTable _childIdTable(_$AppDatabase db) =>
      db.children.createAlias('exposures__child_id__children__id');

  $$ChildrenTableProcessedTableManager get childId {
    final $_column = $_itemColumn<String>('child_id')!;

    final manager = $$ChildrenTableTableManager(
      $_db,
      $_db.children,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_childIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ExposuresTableFilterComposer
    extends Composer<_$AppDatabase, $ExposuresTable> {
  $$ExposuresTableFilterComposer({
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

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get createdAt =>
      $composableBuilder(
        column: $table.createdAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get updatedAt =>
      $composableBuilder(
        column: $table.updatedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get author => $composableBuilder(
    column: $table.author,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, int> get deletedAt =>
      $composableBuilder(
        column: $table.deletedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<Day, Day, String> get day =>
      $composableBuilder(
        column: $table.day,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get factor => $composableBuilder(
    column: $table.factor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<ClockTime?, ClockTime, String> get time =>
      $composableBuilder(
        column: $table.time,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  $$ChildrenTableFilterComposer get childId {
    final $$ChildrenTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.childId,
      referencedTable: $db.children,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChildrenTableFilterComposer(
            $db: $db,
            $table: $db.children,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ExposuresTableOrderingComposer
    extends Composer<_$AppDatabase, $ExposuresTable> {
  $$ExposuresTableOrderingComposer({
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

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get author => $composableBuilder(
    column: $table.author,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get factor => $composableBuilder(
    column: $table.factor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get time => $composableBuilder(
    column: $table.time,
    builder: (column) => ColumnOrderings(column),
  );

  $$ChildrenTableOrderingComposer get childId {
    final $$ChildrenTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.childId,
      referencedTable: $db.children,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChildrenTableOrderingComposer(
            $db: $db,
            $table: $db.children,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ExposuresTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExposuresTable> {
  $$ExposuresTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get revision =>
      $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  GeneratedColumn<String> get author =>
      $composableBuilder(column: $table.author, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime?, int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Day, String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<String> get factor =>
      $composableBuilder(column: $table.factor, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ClockTime?, String> get time =>
      $composableBuilder(column: $table.time, builder: (column) => column);

  $$ChildrenTableAnnotationComposer get childId {
    final $$ChildrenTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.childId,
      referencedTable: $db.children,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChildrenTableAnnotationComposer(
            $db: $db,
            $table: $db.children,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ExposuresTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ExposuresTable,
          Exposure,
          $$ExposuresTableFilterComposer,
          $$ExposuresTableOrderingComposer,
          $$ExposuresTableAnnotationComposer,
          $$ExposuresTableCreateCompanionBuilder,
          $$ExposuresTableUpdateCompanionBuilder,
          (Exposure, $$ExposuresTableReferences),
          Exposure,
          PrefetchHooks Function({bool childId})
        > {
  $$ExposuresTableTableManager(_$AppDatabase db, $ExposuresTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExposuresTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExposuresTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExposuresTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> childId = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<String> deviceId = const Value.absent(),
                Value<String?> author = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<Day> day = const Value.absent(),
                Value<String> factor = const Value.absent(),
                Value<ClockTime?> time = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExposuresCompanion(
                childId: childId,
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                deviceId: deviceId,
                author: author,
                deletedAt: deletedAt,
                day: day,
                factor: factor,
                time: time,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String childId,
                required String id,
                required DateTime createdAt,
                required DateTime updatedAt,
                required int revision,
                required String deviceId,
                Value<String?> author = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                required Day day,
                required String factor,
                Value<ClockTime?> time = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExposuresCompanion.insert(
                childId: childId,
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                deviceId: deviceId,
                author: author,
                deletedAt: deletedAt,
                day: day,
                factor: factor,
                time: time,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ExposuresTable, Exposure>(table),
                  $$ExposuresTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({childId = false}) {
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
                    if (childId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.childId,
                        referencedTable: $$ExposuresTableReferences
                            ._childIdTable(db),
                        referencedColumn: $$ExposuresTableReferences
                            ._childIdTable(db)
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

typedef $$ExposuresTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ExposuresTable,
      Exposure,
      $$ExposuresTableFilterComposer,
      $$ExposuresTableOrderingComposer,
      $$ExposuresTableAnnotationComposer,
      $$ExposuresTableCreateCompanionBuilder,
      $$ExposuresTableUpdateCompanionBuilder,
      (Exposure, $$ExposuresTableReferences),
      Exposure,
      PrefetchHooks Function({bool childId})
    >;
typedef $$PlanChangesTableCreateCompanionBuilder =
    PlanChangesCompanion Function({
      required String childId,
      required String id,
      required DateTime createdAt,
      required DateTime updatedAt,
      required int revision,
      required String deviceId,
      Value<String?> author,
      Value<DateTime?> deletedAt,
      required String planItemId,
      required Day changedOn,
      required PlanChangeType type,
      Value<String?> before,
      Value<String?> after,
      Value<String?> reason,
      Value<String?> previous,
      Value<int> rowid,
    });
typedef $$PlanChangesTableUpdateCompanionBuilder =
    PlanChangesCompanion Function({
      Value<String> childId,
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> revision,
      Value<String> deviceId,
      Value<String?> author,
      Value<DateTime?> deletedAt,
      Value<String> planItemId,
      Value<Day> changedOn,
      Value<PlanChangeType> type,
      Value<String?> before,
      Value<String?> after,
      Value<String?> reason,
      Value<String?> previous,
      Value<int> rowid,
    });

final class $$PlanChangesTableReferences
    extends BaseReferences<_$AppDatabase, $PlanChangesTable, PlanChange> {
  $$PlanChangesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ChildrenTable _childIdTable(_$AppDatabase db) =>
      db.children.createAlias('plan_changes__child_id__children__id');

  $$ChildrenTableProcessedTableManager get childId {
    final $_column = $_itemColumn<String>('child_id')!;

    final manager = $$ChildrenTableTableManager(
      $_db,
      $_db.children,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_childIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $PlanItemsTable _planItemIdTable(_$AppDatabase db) =>
      db.planItems.createAlias('plan_changes__plan_item_id__plan_items__id');

  $$PlanItemsTableProcessedTableManager get planItemId {
    final $_column = $_itemColumn<String>('plan_item_id')!;

    final manager = $$PlanItemsTableTableManager(
      $_db,
      $_db.planItems,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_planItemIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PlanChangesTableFilterComposer
    extends Composer<_$AppDatabase, $PlanChangesTable> {
  $$PlanChangesTableFilterComposer({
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

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get createdAt =>
      $composableBuilder(
        column: $table.createdAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get updatedAt =>
      $composableBuilder(
        column: $table.updatedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get author => $composableBuilder(
    column: $table.author,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, int> get deletedAt =>
      $composableBuilder(
        column: $table.deletedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<Day, Day, String> get changedOn =>
      $composableBuilder(
        column: $table.changedOn,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<PlanChangeType, PlanChangeType, String>
  get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get before => $composableBuilder(
    column: $table.before,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get after => $composableBuilder(
    column: $table.after,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get previous => $composableBuilder(
    column: $table.previous,
    builder: (column) => ColumnFilters(column),
  );

  $$ChildrenTableFilterComposer get childId {
    final $$ChildrenTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.childId,
      referencedTable: $db.children,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChildrenTableFilterComposer(
            $db: $db,
            $table: $db.children,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PlanItemsTableFilterComposer get planItemId {
    final $$PlanItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.planItemId,
      referencedTable: $db.planItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlanItemsTableFilterComposer(
            $db: $db,
            $table: $db.planItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlanChangesTableOrderingComposer
    extends Composer<_$AppDatabase, $PlanChangesTable> {
  $$PlanChangesTableOrderingComposer({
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

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get author => $composableBuilder(
    column: $table.author,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get changedOn => $composableBuilder(
    column: $table.changedOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get before => $composableBuilder(
    column: $table.before,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get after => $composableBuilder(
    column: $table.after,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get previous => $composableBuilder(
    column: $table.previous,
    builder: (column) => ColumnOrderings(column),
  );

  $$ChildrenTableOrderingComposer get childId {
    final $$ChildrenTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.childId,
      referencedTable: $db.children,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChildrenTableOrderingComposer(
            $db: $db,
            $table: $db.children,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PlanItemsTableOrderingComposer get planItemId {
    final $$PlanItemsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.planItemId,
      referencedTable: $db.planItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlanItemsTableOrderingComposer(
            $db: $db,
            $table: $db.planItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlanChangesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PlanChangesTable> {
  $$PlanChangesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get revision =>
      $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  GeneratedColumn<String> get author =>
      $composableBuilder(column: $table.author, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime?, int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Day, String> get changedOn =>
      $composableBuilder(column: $table.changedOn, builder: (column) => column);

  GeneratedColumnWithTypeConverter<PlanChangeType, String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get before =>
      $composableBuilder(column: $table.before, builder: (column) => column);

  GeneratedColumn<String> get after =>
      $composableBuilder(column: $table.after, builder: (column) => column);

  GeneratedColumn<String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => column);

  GeneratedColumn<String> get previous =>
      $composableBuilder(column: $table.previous, builder: (column) => column);

  $$ChildrenTableAnnotationComposer get childId {
    final $$ChildrenTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.childId,
      referencedTable: $db.children,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChildrenTableAnnotationComposer(
            $db: $db,
            $table: $db.children,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PlanItemsTableAnnotationComposer get planItemId {
    final $$PlanItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.planItemId,
      referencedTable: $db.planItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlanItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.planItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlanChangesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PlanChangesTable,
          PlanChange,
          $$PlanChangesTableFilterComposer,
          $$PlanChangesTableOrderingComposer,
          $$PlanChangesTableAnnotationComposer,
          $$PlanChangesTableCreateCompanionBuilder,
          $$PlanChangesTableUpdateCompanionBuilder,
          (PlanChange, $$PlanChangesTableReferences),
          PlanChange,
          PrefetchHooks Function({bool childId, bool planItemId})
        > {
  $$PlanChangesTableTableManager(_$AppDatabase db, $PlanChangesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlanChangesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlanChangesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlanChangesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> childId = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<String> deviceId = const Value.absent(),
                Value<String?> author = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String> planItemId = const Value.absent(),
                Value<Day> changedOn = const Value.absent(),
                Value<PlanChangeType> type = const Value.absent(),
                Value<String?> before = const Value.absent(),
                Value<String?> after = const Value.absent(),
                Value<String?> reason = const Value.absent(),
                Value<String?> previous = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlanChangesCompanion(
                childId: childId,
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                deviceId: deviceId,
                author: author,
                deletedAt: deletedAt,
                planItemId: planItemId,
                changedOn: changedOn,
                type: type,
                before: before,
                after: after,
                reason: reason,
                previous: previous,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String childId,
                required String id,
                required DateTime createdAt,
                required DateTime updatedAt,
                required int revision,
                required String deviceId,
                Value<String?> author = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                required String planItemId,
                required Day changedOn,
                required PlanChangeType type,
                Value<String?> before = const Value.absent(),
                Value<String?> after = const Value.absent(),
                Value<String?> reason = const Value.absent(),
                Value<String?> previous = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlanChangesCompanion.insert(
                childId: childId,
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                deviceId: deviceId,
                author: author,
                deletedAt: deletedAt,
                planItemId: planItemId,
                changedOn: changedOn,
                type: type,
                before: before,
                after: after,
                reason: reason,
                previous: previous,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PlanChangesTable, PlanChange>(table),
                  $$PlanChangesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({childId = false, planItemId = false}) {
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
                    if (childId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.childId,
                        referencedTable: $$PlanChangesTableReferences
                            ._childIdTable(db),
                        referencedColumn: $$PlanChangesTableReferences
                            ._childIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (planItemId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.planItemId,
                        referencedTable: $$PlanChangesTableReferences
                            ._planItemIdTable(db),
                        referencedColumn: $$PlanChangesTableReferences
                            ._planItemIdTable(db)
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

typedef $$PlanChangesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PlanChangesTable,
      PlanChange,
      $$PlanChangesTableFilterComposer,
      $$PlanChangesTableOrderingComposer,
      $$PlanChangesTableAnnotationComposer,
      $$PlanChangesTableCreateCompanionBuilder,
      $$PlanChangesTableUpdateCompanionBuilder,
      (PlanChange, $$PlanChangesTableReferences),
      PlanChange,
      PrefetchHooks Function({bool childId, bool planItemId})
    >;
typedef $$IntakesTableCreateCompanionBuilder = IntakesCompanion Function({
  required String childId,
  required String id,
  required DateTime createdAt,
  required DateTime updatedAt,
  required int revision,
  required String deviceId,
  Value<String?> author,
  Value<DateTime?> deletedAt,
  Value<String?> doseAmount,
  Value<DoseUnit?> doseUnit,
  Value<String?> doseConcentration,
  Value<String?> doseFlow,
  Value<String?> doseMinutes,
  Value<double?> doseDropsPerMl,
  required String planItemId,
  required Day day,
  Value<ClockTime?> plannedTime,
  required IntakeStatus status,
  Value<DateTime?> takenAt,
  Value<int?> takenAtOffset,
  Value<String?> actualAmount,
  Value<String?> missedReason,
  Value<String?> givenBy,
  Value<int> rowid,
});
typedef $$IntakesTableUpdateCompanionBuilder = IntakesCompanion Function({
  Value<String> childId,
  Value<String> id,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<int> revision,
  Value<String> deviceId,
  Value<String?> author,
  Value<DateTime?> deletedAt,
  Value<String?> doseAmount,
  Value<DoseUnit?> doseUnit,
  Value<String?> doseConcentration,
  Value<String?> doseFlow,
  Value<String?> doseMinutes,
  Value<double?> doseDropsPerMl,
  Value<String> planItemId,
  Value<Day> day,
  Value<ClockTime?> plannedTime,
  Value<IntakeStatus> status,
  Value<DateTime?> takenAt,
  Value<int?> takenAtOffset,
  Value<String?> actualAmount,
  Value<String?> missedReason,
  Value<String?> givenBy,
  Value<int> rowid,
});

final class $$IntakesTableReferences
    extends BaseReferences<_$AppDatabase, $IntakesTable, Intake> {
  $$IntakesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ChildrenTable _childIdTable(_$AppDatabase db) =>
      db.children.createAlias('intakes__child_id__children__id');

  $$ChildrenTableProcessedTableManager get childId {
    final $_column = $_itemColumn<String>('child_id')!;

    final manager = $$ChildrenTableTableManager(
      $_db,
      $_db.children,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_childIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $PlanItemsTable _planItemIdTable(_$AppDatabase db) =>
      db.planItems.createAlias('intakes__plan_item_id__plan_items__id');

  $$PlanItemsTableProcessedTableManager get planItemId {
    final $_column = $_itemColumn<String>('plan_item_id')!;

    final manager = $$PlanItemsTableTableManager(
      $_db,
      $_db.planItems,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_planItemIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$IntakesTableFilterComposer
    extends Composer<_$AppDatabase, $IntakesTable> {
  $$IntakesTableFilterComposer({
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

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get createdAt =>
      $composableBuilder(
        column: $table.createdAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get updatedAt =>
      $composableBuilder(
        column: $table.updatedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get author => $composableBuilder(
    column: $table.author,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, int> get deletedAt =>
      $composableBuilder(
        column: $table.deletedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get doseAmount => $composableBuilder(
    column: $table.doseAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DoseUnit?, DoseUnit, String> get doseUnit =>
      $composableBuilder(
        column: $table.doseUnit,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get doseConcentration => $composableBuilder(
    column: $table.doseConcentration,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get doseFlow => $composableBuilder(
    column: $table.doseFlow,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get doseMinutes => $composableBuilder(
    column: $table.doseMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get doseDropsPerMl => $composableBuilder(
    column: $table.doseDropsPerMl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Day, Day, String> get day =>
      $composableBuilder(
        column: $table.day,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<ClockTime?, ClockTime, String>
  get plannedTime => $composableBuilder(
    column: $table.plannedTime,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<IntakeStatus, IntakeStatus, String>
  get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, int> get takenAt =>
      $composableBuilder(
        column: $table.takenAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get takenAtOffset => $composableBuilder(
    column: $table.takenAtOffset,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get actualAmount => $composableBuilder(
    column: $table.actualAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get missedReason => $composableBuilder(
    column: $table.missedReason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get givenBy => $composableBuilder(
    column: $table.givenBy,
    builder: (column) => ColumnFilters(column),
  );

  $$ChildrenTableFilterComposer get childId {
    final $$ChildrenTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.childId,
      referencedTable: $db.children,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChildrenTableFilterComposer(
            $db: $db,
            $table: $db.children,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PlanItemsTableFilterComposer get planItemId {
    final $$PlanItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.planItemId,
      referencedTable: $db.planItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlanItemsTableFilterComposer(
            $db: $db,
            $table: $db.planItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$IntakesTableOrderingComposer
    extends Composer<_$AppDatabase, $IntakesTable> {
  $$IntakesTableOrderingComposer({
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

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get author => $composableBuilder(
    column: $table.author,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get doseAmount => $composableBuilder(
    column: $table.doseAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get doseUnit => $composableBuilder(
    column: $table.doseUnit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get doseConcentration => $composableBuilder(
    column: $table.doseConcentration,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get doseFlow => $composableBuilder(
    column: $table.doseFlow,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get doseMinutes => $composableBuilder(
    column: $table.doseMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get doseDropsPerMl => $composableBuilder(
    column: $table.doseDropsPerMl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get plannedTime => $composableBuilder(
    column: $table.plannedTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get takenAt => $composableBuilder(
    column: $table.takenAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get takenAtOffset => $composableBuilder(
    column: $table.takenAtOffset,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get actualAmount => $composableBuilder(
    column: $table.actualAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get missedReason => $composableBuilder(
    column: $table.missedReason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get givenBy => $composableBuilder(
    column: $table.givenBy,
    builder: (column) => ColumnOrderings(column),
  );

  $$ChildrenTableOrderingComposer get childId {
    final $$ChildrenTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.childId,
      referencedTable: $db.children,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChildrenTableOrderingComposer(
            $db: $db,
            $table: $db.children,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PlanItemsTableOrderingComposer get planItemId {
    final $$PlanItemsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.planItemId,
      referencedTable: $db.planItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlanItemsTableOrderingComposer(
            $db: $db,
            $table: $db.planItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$IntakesTableAnnotationComposer
    extends Composer<_$AppDatabase, $IntakesTable> {
  $$IntakesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get revision =>
      $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  GeneratedColumn<String> get author =>
      $composableBuilder(column: $table.author, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime?, int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get doseAmount => $composableBuilder(
    column: $table.doseAmount,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<DoseUnit?, String> get doseUnit =>
      $composableBuilder(column: $table.doseUnit, builder: (column) => column);

  GeneratedColumn<String> get doseConcentration => $composableBuilder(
    column: $table.doseConcentration,
    builder: (column) => column,
  );

  GeneratedColumn<String> get doseFlow =>
      $composableBuilder(column: $table.doseFlow, builder: (column) => column);

  GeneratedColumn<String> get doseMinutes => $composableBuilder(
    column: $table.doseMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<double> get doseDropsPerMl => $composableBuilder(
    column: $table.doseDropsPerMl,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<Day, String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ClockTime?, String> get plannedTime =>
      $composableBuilder(
        column: $table.plannedTime,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<IntakeStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime?, int> get takenAt =>
      $composableBuilder(column: $table.takenAt, builder: (column) => column);

  GeneratedColumn<int> get takenAtOffset => $composableBuilder(
    column: $table.takenAtOffset,
    builder: (column) => column,
  );

  GeneratedColumn<String> get actualAmount => $composableBuilder(
    column: $table.actualAmount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get missedReason => $composableBuilder(
    column: $table.missedReason,
    builder: (column) => column,
  );

  GeneratedColumn<String> get givenBy =>
      $composableBuilder(column: $table.givenBy, builder: (column) => column);

  $$ChildrenTableAnnotationComposer get childId {
    final $$ChildrenTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.childId,
      referencedTable: $db.children,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChildrenTableAnnotationComposer(
            $db: $db,
            $table: $db.children,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PlanItemsTableAnnotationComposer get planItemId {
    final $$PlanItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.planItemId,
      referencedTable: $db.planItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlanItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.planItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$IntakesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $IntakesTable,
          Intake,
          $$IntakesTableFilterComposer,
          $$IntakesTableOrderingComposer,
          $$IntakesTableAnnotationComposer,
          $$IntakesTableCreateCompanionBuilder,
          $$IntakesTableUpdateCompanionBuilder,
          (Intake, $$IntakesTableReferences),
          Intake,
          PrefetchHooks Function({bool childId, bool planItemId})
        > {
  $$IntakesTableTableManager(_$AppDatabase db, $IntakesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$IntakesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$IntakesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$IntakesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> childId = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<String> deviceId = const Value.absent(),
                Value<String?> author = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String?> doseAmount = const Value.absent(),
                Value<DoseUnit?> doseUnit = const Value.absent(),
                Value<String?> doseConcentration = const Value.absent(),
                Value<String?> doseFlow = const Value.absent(),
                Value<String?> doseMinutes = const Value.absent(),
                Value<double?> doseDropsPerMl = const Value.absent(),
                Value<String> planItemId = const Value.absent(),
                Value<Day> day = const Value.absent(),
                Value<ClockTime?> plannedTime = const Value.absent(),
                Value<IntakeStatus> status = const Value.absent(),
                Value<DateTime?> takenAt = const Value.absent(),
                Value<int?> takenAtOffset = const Value.absent(),
                Value<String?> actualAmount = const Value.absent(),
                Value<String?> missedReason = const Value.absent(),
                Value<String?> givenBy = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => IntakesCompanion(
                childId: childId,
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                deviceId: deviceId,
                author: author,
                deletedAt: deletedAt,
                doseAmount: doseAmount,
                doseUnit: doseUnit,
                doseConcentration: doseConcentration,
                doseFlow: doseFlow,
                doseMinutes: doseMinutes,
                doseDropsPerMl: doseDropsPerMl,
                planItemId: planItemId,
                day: day,
                plannedTime: plannedTime,
                status: status,
                takenAt: takenAt,
                takenAtOffset: takenAtOffset,
                actualAmount: actualAmount,
                missedReason: missedReason,
                givenBy: givenBy,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String childId,
                required String id,
                required DateTime createdAt,
                required DateTime updatedAt,
                required int revision,
                required String deviceId,
                Value<String?> author = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String?> doseAmount = const Value.absent(),
                Value<DoseUnit?> doseUnit = const Value.absent(),
                Value<String?> doseConcentration = const Value.absent(),
                Value<String?> doseFlow = const Value.absent(),
                Value<String?> doseMinutes = const Value.absent(),
                Value<double?> doseDropsPerMl = const Value.absent(),
                required String planItemId,
                required Day day,
                Value<ClockTime?> plannedTime = const Value.absent(),
                required IntakeStatus status,
                Value<DateTime?> takenAt = const Value.absent(),
                Value<int?> takenAtOffset = const Value.absent(),
                Value<String?> actualAmount = const Value.absent(),
                Value<String?> missedReason = const Value.absent(),
                Value<String?> givenBy = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => IntakesCompanion.insert(
                childId: childId,
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                deviceId: deviceId,
                author: author,
                deletedAt: deletedAt,
                doseAmount: doseAmount,
                doseUnit: doseUnit,
                doseConcentration: doseConcentration,
                doseFlow: doseFlow,
                doseMinutes: doseMinutes,
                doseDropsPerMl: doseDropsPerMl,
                planItemId: planItemId,
                day: day,
                plannedTime: plannedTime,
                status: status,
                takenAt: takenAt,
                takenAtOffset: takenAtOffset,
                actualAmount: actualAmount,
                missedReason: missedReason,
                givenBy: givenBy,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$IntakesTable, Intake>(table),
                  $$IntakesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({childId = false, planItemId = false}) {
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
                    if (childId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.childId,
                        referencedTable: $$IntakesTableReferences._childIdTable(
                          db,
                        ),
                        referencedColumn: $$IntakesTableReferences
                            ._childIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (planItemId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.planItemId,
                        referencedTable: $$IntakesTableReferences
                            ._planItemIdTable(db),
                        referencedColumn: $$IntakesTableReferences
                            ._planItemIdTable(db)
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

typedef $$IntakesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $IntakesTable,
      Intake,
      $$IntakesTableFilterComposer,
      $$IntakesTableOrderingComposer,
      $$IntakesTableAnnotationComposer,
      $$IntakesTableCreateCompanionBuilder,
      $$IntakesTableUpdateCompanionBuilder,
      (Intake, $$IntakesTableReferences),
      Intake,
      PrefetchHooks Function({bool childId, bool planItemId})
    >;
typedef $$ObservationsTableCreateCompanionBuilder =
    ObservationsCompanion Function({
      required String childId,
      required String id,
      required DateTime createdAt,
      required DateTime updatedAt,
      required int revision,
      required String deviceId,
      Value<String?> author,
      Value<DateTime?> deletedAt,
      Value<String?> episodeId,
      Value<String?> planItemId,
      required Day day,
      Value<ClockTime?> time,
      required ObservationKind kind,
      Value<double?> numericValue,
      Value<StateGrade?> grade,
      Value<Day?> endedOn,
      Value<String?> description,
      Value<Answer?> anaesthesia,
      Value<Answer?> hadComplications,
      Value<String?> complications,
      Value<int> rowid,
    });
typedef $$ObservationsTableUpdateCompanionBuilder =
    ObservationsCompanion Function({
      Value<String> childId,
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> revision,
      Value<String> deviceId,
      Value<String?> author,
      Value<DateTime?> deletedAt,
      Value<String?> episodeId,
      Value<String?> planItemId,
      Value<Day> day,
      Value<ClockTime?> time,
      Value<ObservationKind> kind,
      Value<double?> numericValue,
      Value<StateGrade?> grade,
      Value<Day?> endedOn,
      Value<String?> description,
      Value<Answer?> anaesthesia,
      Value<Answer?> hadComplications,
      Value<String?> complications,
      Value<int> rowid,
    });

final class $$ObservationsTableReferences
    extends BaseReferences<_$AppDatabase, $ObservationsTable, Observation> {
  $$ObservationsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ChildrenTable _childIdTable(_$AppDatabase db) =>
      db.children.createAlias('observations__child_id__children__id');

  $$ChildrenTableProcessedTableManager get childId {
    final $_column = $_itemColumn<String>('child_id')!;

    final manager = $$ChildrenTableTableManager(
      $_db,
      $_db.children,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_childIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $EpisodesTable _episodeIdTable(_$AppDatabase db) =>
      db.episodes.createAlias('observations__episode_id__episodes__id');

  $$EpisodesTableProcessedTableManager? get episodeId {
    final $_column = $_itemColumn<String>('episode_id');
    if ($_column == null) return null;
    final manager = $$EpisodesTableTableManager(
      $_db,
      $_db.episodes,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_episodeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $PlanItemsTable _planItemIdTable(_$AppDatabase db) =>
      db.planItems.createAlias('observations__plan_item_id__plan_items__id');

  $$PlanItemsTableProcessedTableManager? get planItemId {
    final $_column = $_itemColumn<String>('plan_item_id');
    if ($_column == null) return null;
    final manager = $$PlanItemsTableTableManager(
      $_db,
      $_db.planItems,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_planItemIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ObservationsTableFilterComposer
    extends Composer<_$AppDatabase, $ObservationsTable> {
  $$ObservationsTableFilterComposer({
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

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get createdAt =>
      $composableBuilder(
        column: $table.createdAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get updatedAt =>
      $composableBuilder(
        column: $table.updatedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get author => $composableBuilder(
    column: $table.author,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, int> get deletedAt =>
      $composableBuilder(
        column: $table.deletedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<Day, Day, String> get day =>
      $composableBuilder(
        column: $table.day,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<ClockTime?, ClockTime, String> get time =>
      $composableBuilder(
        column: $table.time,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<ObservationKind, ObservationKind, String>
  get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<double> get numericValue => $composableBuilder(
    column: $table.numericValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<StateGrade?, StateGrade, String> get grade =>
      $composableBuilder(
        column: $table.grade,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<Day?, Day, String> get endedOn =>
      $composableBuilder(
        column: $table.endedOn,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Answer?, Answer, String> get anaesthesia =>
      $composableBuilder(
        column: $table.anaesthesia,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<Answer?, Answer, String>
  get hadComplications => $composableBuilder(
    column: $table.hadComplications,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get complications => $composableBuilder(
    column: $table.complications,
    builder: (column) => ColumnFilters(column),
  );

  $$ChildrenTableFilterComposer get childId {
    final $$ChildrenTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.childId,
      referencedTable: $db.children,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChildrenTableFilterComposer(
            $db: $db,
            $table: $db.children,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$EpisodesTableFilterComposer get episodeId {
    final $$EpisodesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.episodeId,
      referencedTable: $db.episodes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EpisodesTableFilterComposer(
            $db: $db,
            $table: $db.episodes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PlanItemsTableFilterComposer get planItemId {
    final $$PlanItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.planItemId,
      referencedTable: $db.planItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlanItemsTableFilterComposer(
            $db: $db,
            $table: $db.planItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ObservationsTableOrderingComposer
    extends Composer<_$AppDatabase, $ObservationsTable> {
  $$ObservationsTableOrderingComposer({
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

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get author => $composableBuilder(
    column: $table.author,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get time => $composableBuilder(
    column: $table.time,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get numericValue => $composableBuilder(
    column: $table.numericValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get grade => $composableBuilder(
    column: $table.grade,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get endedOn => $composableBuilder(
    column: $table.endedOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get anaesthesia => $composableBuilder(
    column: $table.anaesthesia,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get hadComplications => $composableBuilder(
    column: $table.hadComplications,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get complications => $composableBuilder(
    column: $table.complications,
    builder: (column) => ColumnOrderings(column),
  );

  $$ChildrenTableOrderingComposer get childId {
    final $$ChildrenTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.childId,
      referencedTable: $db.children,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChildrenTableOrderingComposer(
            $db: $db,
            $table: $db.children,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$EpisodesTableOrderingComposer get episodeId {
    final $$EpisodesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.episodeId,
      referencedTable: $db.episodes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EpisodesTableOrderingComposer(
            $db: $db,
            $table: $db.episodes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PlanItemsTableOrderingComposer get planItemId {
    final $$PlanItemsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.planItemId,
      referencedTable: $db.planItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlanItemsTableOrderingComposer(
            $db: $db,
            $table: $db.planItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ObservationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ObservationsTable> {
  $$ObservationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get revision =>
      $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  GeneratedColumn<String> get author =>
      $composableBuilder(column: $table.author, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime?, int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Day, String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ClockTime?, String> get time =>
      $composableBuilder(column: $table.time, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ObservationKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<double> get numericValue => $composableBuilder(
    column: $table.numericValue,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<StateGrade?, String> get grade =>
      $composableBuilder(column: $table.grade, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Day?, String> get endedOn =>
      $composableBuilder(column: $table.endedOn, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<Answer?, String> get anaesthesia =>
      $composableBuilder(
        column: $table.anaesthesia,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<Answer?, String> get hadComplications =>
      $composableBuilder(
        column: $table.hadComplications,
        builder: (column) => column,
      );

  GeneratedColumn<String> get complications => $composableBuilder(
    column: $table.complications,
    builder: (column) => column,
  );

  $$ChildrenTableAnnotationComposer get childId {
    final $$ChildrenTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.childId,
      referencedTable: $db.children,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChildrenTableAnnotationComposer(
            $db: $db,
            $table: $db.children,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$EpisodesTableAnnotationComposer get episodeId {
    final $$EpisodesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.episodeId,
      referencedTable: $db.episodes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EpisodesTableAnnotationComposer(
            $db: $db,
            $table: $db.episodes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PlanItemsTableAnnotationComposer get planItemId {
    final $$PlanItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.planItemId,
      referencedTable: $db.planItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlanItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.planItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ObservationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ObservationsTable,
          Observation,
          $$ObservationsTableFilterComposer,
          $$ObservationsTableOrderingComposer,
          $$ObservationsTableAnnotationComposer,
          $$ObservationsTableCreateCompanionBuilder,
          $$ObservationsTableUpdateCompanionBuilder,
          (Observation, $$ObservationsTableReferences),
          Observation,
          PrefetchHooks Function({
            bool childId,
            bool episodeId,
            bool planItemId,
          })
        > {
  $$ObservationsTableTableManager(_$AppDatabase db, $ObservationsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ObservationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ObservationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ObservationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> childId = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<String> deviceId = const Value.absent(),
                Value<String?> author = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String?> episodeId = const Value.absent(),
                Value<String?> planItemId = const Value.absent(),
                Value<Day> day = const Value.absent(),
                Value<ClockTime?> time = const Value.absent(),
                Value<ObservationKind> kind = const Value.absent(),
                Value<double?> numericValue = const Value.absent(),
                Value<StateGrade?> grade = const Value.absent(),
                Value<Day?> endedOn = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<Answer?> anaesthesia = const Value.absent(),
                Value<Answer?> hadComplications = const Value.absent(),
                Value<String?> complications = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ObservationsCompanion(
                childId: childId,
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                deviceId: deviceId,
                author: author,
                deletedAt: deletedAt,
                episodeId: episodeId,
                planItemId: planItemId,
                day: day,
                time: time,
                kind: kind,
                numericValue: numericValue,
                grade: grade,
                endedOn: endedOn,
                description: description,
                anaesthesia: anaesthesia,
                hadComplications: hadComplications,
                complications: complications,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String childId,
                required String id,
                required DateTime createdAt,
                required DateTime updatedAt,
                required int revision,
                required String deviceId,
                Value<String?> author = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String?> episodeId = const Value.absent(),
                Value<String?> planItemId = const Value.absent(),
                required Day day,
                Value<ClockTime?> time = const Value.absent(),
                required ObservationKind kind,
                Value<double?> numericValue = const Value.absent(),
                Value<StateGrade?> grade = const Value.absent(),
                Value<Day?> endedOn = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<Answer?> anaesthesia = const Value.absent(),
                Value<Answer?> hadComplications = const Value.absent(),
                Value<String?> complications = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ObservationsCompanion.insert(
                childId: childId,
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                deviceId: deviceId,
                author: author,
                deletedAt: deletedAt,
                episodeId: episodeId,
                planItemId: planItemId,
                day: day,
                time: time,
                kind: kind,
                numericValue: numericValue,
                grade: grade,
                endedOn: endedOn,
                description: description,
                anaesthesia: anaesthesia,
                hadComplications: hadComplications,
                complications: complications,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ObservationsTable, Observation>(table),
                  $$ObservationsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({childId = false, episodeId = false, planItemId = false}) {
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
                        if (childId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.childId,
                            referencedTable: $$ObservationsTableReferences
                                ._childIdTable(db),
                            referencedColumn: $$ObservationsTableReferences
                                ._childIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (episodeId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.episodeId,
                            referencedTable: $$ObservationsTableReferences
                                ._episodeIdTable(db),
                            referencedColumn: $$ObservationsTableReferences
                                ._episodeIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (planItemId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.planItemId,
                            referencedTable: $$ObservationsTableReferences
                                ._planItemIdTable(db),
                            referencedColumn: $$ObservationsTableReferences
                                ._planItemIdTable(db)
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

typedef $$ObservationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ObservationsTable,
      Observation,
      $$ObservationsTableFilterComposer,
      $$ObservationsTableOrderingComposer,
      $$ObservationsTableAnnotationComposer,
      $$ObservationsTableCreateCompanionBuilder,
      $$ObservationsTableUpdateCompanionBuilder,
      (Observation, $$ObservationsTableReferences),
      Observation,
      PrefetchHooks Function({bool childId, bool episodeId, bool planItemId})
    >;
typedef $$AttachmentsTableCreateCompanionBuilder =
    AttachmentsCompanion Function({
      required String childId,
      required String id,
      required DateTime createdAt,
      required DateTime updatedAt,
      required int revision,
      required String deviceId,
      Value<String?> author,
      Value<DateTime?> deletedAt,
      Value<String?> episodeId,
      Value<String?> planItemId,
      required AttachmentKind kind,
      required String fileName,
      required int byteSize,
      Value<int?> durationSeconds,
      required DateTime takenAt,
      required int takenAtOffset,
      Value<int> rowid,
    });
typedef $$AttachmentsTableUpdateCompanionBuilder =
    AttachmentsCompanion Function({
      Value<String> childId,
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> revision,
      Value<String> deviceId,
      Value<String?> author,
      Value<DateTime?> deletedAt,
      Value<String?> episodeId,
      Value<String?> planItemId,
      Value<AttachmentKind> kind,
      Value<String> fileName,
      Value<int> byteSize,
      Value<int?> durationSeconds,
      Value<DateTime> takenAt,
      Value<int> takenAtOffset,
      Value<int> rowid,
    });

final class $$AttachmentsTableReferences
    extends BaseReferences<_$AppDatabase, $AttachmentsTable, Attachment> {
  $$AttachmentsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ChildrenTable _childIdTable(_$AppDatabase db) =>
      db.children.createAlias('attachments__child_id__children__id');

  $$ChildrenTableProcessedTableManager get childId {
    final $_column = $_itemColumn<String>('child_id')!;

    final manager = $$ChildrenTableTableManager(
      $_db,
      $_db.children,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_childIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $EpisodesTable _episodeIdTable(_$AppDatabase db) =>
      db.episodes.createAlias('attachments__episode_id__episodes__id');

  $$EpisodesTableProcessedTableManager? get episodeId {
    final $_column = $_itemColumn<String>('episode_id');
    if ($_column == null) return null;
    final manager = $$EpisodesTableTableManager(
      $_db,
      $_db.episodes,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_episodeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $PlanItemsTable _planItemIdTable(_$AppDatabase db) =>
      db.planItems.createAlias('attachments__plan_item_id__plan_items__id');

  $$PlanItemsTableProcessedTableManager? get planItemId {
    final $_column = $_itemColumn<String>('plan_item_id');
    if ($_column == null) return null;
    final manager = $$PlanItemsTableTableManager(
      $_db,
      $_db.planItems,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_planItemIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$AttachmentsTableFilterComposer
    extends Composer<_$AppDatabase, $AttachmentsTable> {
  $$AttachmentsTableFilterComposer({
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

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get createdAt =>
      $composableBuilder(
        column: $table.createdAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get updatedAt =>
      $composableBuilder(
        column: $table.updatedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get author => $composableBuilder(
    column: $table.author,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, int> get deletedAt =>
      $composableBuilder(
        column: $table.deletedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<AttachmentKind, AttachmentKind, String>
  get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get fileName => $composableBuilder(
    column: $table.fileName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get byteSize => $composableBuilder(
    column: $table.byteSize,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get takenAt =>
      $composableBuilder(
        column: $table.takenAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get takenAtOffset => $composableBuilder(
    column: $table.takenAtOffset,
    builder: (column) => ColumnFilters(column),
  );

  $$ChildrenTableFilterComposer get childId {
    final $$ChildrenTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.childId,
      referencedTable: $db.children,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChildrenTableFilterComposer(
            $db: $db,
            $table: $db.children,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$EpisodesTableFilterComposer get episodeId {
    final $$EpisodesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.episodeId,
      referencedTable: $db.episodes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EpisodesTableFilterComposer(
            $db: $db,
            $table: $db.episodes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PlanItemsTableFilterComposer get planItemId {
    final $$PlanItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.planItemId,
      referencedTable: $db.planItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlanItemsTableFilterComposer(
            $db: $db,
            $table: $db.planItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AttachmentsTableOrderingComposer
    extends Composer<_$AppDatabase, $AttachmentsTable> {
  $$AttachmentsTableOrderingComposer({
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

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get author => $composableBuilder(
    column: $table.author,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fileName => $composableBuilder(
    column: $table.fileName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get byteSize => $composableBuilder(
    column: $table.byteSize,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get takenAt => $composableBuilder(
    column: $table.takenAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get takenAtOffset => $composableBuilder(
    column: $table.takenAtOffset,
    builder: (column) => ColumnOrderings(column),
  );

  $$ChildrenTableOrderingComposer get childId {
    final $$ChildrenTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.childId,
      referencedTable: $db.children,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChildrenTableOrderingComposer(
            $db: $db,
            $table: $db.children,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$EpisodesTableOrderingComposer get episodeId {
    final $$EpisodesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.episodeId,
      referencedTable: $db.episodes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EpisodesTableOrderingComposer(
            $db: $db,
            $table: $db.episodes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PlanItemsTableOrderingComposer get planItemId {
    final $$PlanItemsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.planItemId,
      referencedTable: $db.planItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlanItemsTableOrderingComposer(
            $db: $db,
            $table: $db.planItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AttachmentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AttachmentsTable> {
  $$AttachmentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get revision =>
      $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  GeneratedColumn<String> get author =>
      $composableBuilder(column: $table.author, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime?, int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<AttachmentKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get fileName =>
      $composableBuilder(column: $table.fileName, builder: (column) => column);

  GeneratedColumn<int> get byteSize =>
      $composableBuilder(column: $table.byteSize, builder: (column) => column);

  GeneratedColumn<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<DateTime, int> get takenAt =>
      $composableBuilder(column: $table.takenAt, builder: (column) => column);

  GeneratedColumn<int> get takenAtOffset => $composableBuilder(
    column: $table.takenAtOffset,
    builder: (column) => column,
  );

  $$ChildrenTableAnnotationComposer get childId {
    final $$ChildrenTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.childId,
      referencedTable: $db.children,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChildrenTableAnnotationComposer(
            $db: $db,
            $table: $db.children,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$EpisodesTableAnnotationComposer get episodeId {
    final $$EpisodesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.episodeId,
      referencedTable: $db.episodes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EpisodesTableAnnotationComposer(
            $db: $db,
            $table: $db.episodes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PlanItemsTableAnnotationComposer get planItemId {
    final $$PlanItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.planItemId,
      referencedTable: $db.planItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlanItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.planItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AttachmentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AttachmentsTable,
          Attachment,
          $$AttachmentsTableFilterComposer,
          $$AttachmentsTableOrderingComposer,
          $$AttachmentsTableAnnotationComposer,
          $$AttachmentsTableCreateCompanionBuilder,
          $$AttachmentsTableUpdateCompanionBuilder,
          (Attachment, $$AttachmentsTableReferences),
          Attachment,
          PrefetchHooks Function({
            bool childId,
            bool episodeId,
            bool planItemId,
          })
        > {
  $$AttachmentsTableTableManager(_$AppDatabase db, $AttachmentsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AttachmentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AttachmentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AttachmentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> childId = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<String> deviceId = const Value.absent(),
                Value<String?> author = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String?> episodeId = const Value.absent(),
                Value<String?> planItemId = const Value.absent(),
                Value<AttachmentKind> kind = const Value.absent(),
                Value<String> fileName = const Value.absent(),
                Value<int> byteSize = const Value.absent(),
                Value<int?> durationSeconds = const Value.absent(),
                Value<DateTime> takenAt = const Value.absent(),
                Value<int> takenAtOffset = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AttachmentsCompanion(
                childId: childId,
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                deviceId: deviceId,
                author: author,
                deletedAt: deletedAt,
                episodeId: episodeId,
                planItemId: planItemId,
                kind: kind,
                fileName: fileName,
                byteSize: byteSize,
                durationSeconds: durationSeconds,
                takenAt: takenAt,
                takenAtOffset: takenAtOffset,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String childId,
                required String id,
                required DateTime createdAt,
                required DateTime updatedAt,
                required int revision,
                required String deviceId,
                Value<String?> author = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String?> episodeId = const Value.absent(),
                Value<String?> planItemId = const Value.absent(),
                required AttachmentKind kind,
                required String fileName,
                required int byteSize,
                Value<int?> durationSeconds = const Value.absent(),
                required DateTime takenAt,
                required int takenAtOffset,
                Value<int> rowid = const Value.absent(),
              }) => AttachmentsCompanion.insert(
                childId: childId,
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                deviceId: deviceId,
                author: author,
                deletedAt: deletedAt,
                episodeId: episodeId,
                planItemId: planItemId,
                kind: kind,
                fileName: fileName,
                byteSize: byteSize,
                durationSeconds: durationSeconds,
                takenAt: takenAt,
                takenAtOffset: takenAtOffset,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AttachmentsTable, Attachment>(table),
                  $$AttachmentsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({childId = false, episodeId = false, planItemId = false}) {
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
                        if (childId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.childId,
                            referencedTable: $$AttachmentsTableReferences
                                ._childIdTable(db),
                            referencedColumn: $$AttachmentsTableReferences
                                ._childIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (episodeId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.episodeId,
                            referencedTable: $$AttachmentsTableReferences
                                ._episodeIdTable(db),
                            referencedColumn: $$AttachmentsTableReferences
                                ._episodeIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (planItemId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.planItemId,
                            referencedTable: $$AttachmentsTableReferences
                                ._planItemIdTable(db),
                            referencedColumn: $$AttachmentsTableReferences
                                ._planItemIdTable(db)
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

typedef $$AttachmentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AttachmentsTable,
      Attachment,
      $$AttachmentsTableFilterComposer,
      $$AttachmentsTableOrderingComposer,
      $$AttachmentsTableAnnotationComposer,
      $$AttachmentsTableCreateCompanionBuilder,
      $$AttachmentsTableUpdateCompanionBuilder,
      (Attachment, $$AttachmentsTableReferences),
      Attachment,
      PrefetchHooks Function({bool childId, bool episodeId, bool planItemId})
    >;
typedef $$RecordChangesTableCreateCompanionBuilder =
    RecordChangesCompanion Function({
      required String id,
      required String childId,
      required String changedTable,
      required String recordId,
      required DateTime changedAt,
      required String deviceId,
      Value<String?> author,
      required Map<String, Object?> before,
      Value<bool> fromImport,
      Value<int> rowid,
    });
typedef $$RecordChangesTableUpdateCompanionBuilder =
    RecordChangesCompanion Function({
      Value<String> id,
      Value<String> childId,
      Value<String> changedTable,
      Value<String> recordId,
      Value<DateTime> changedAt,
      Value<String> deviceId,
      Value<String?> author,
      Value<Map<String, Object?>> before,
      Value<bool> fromImport,
      Value<int> rowid,
    });

final class $$RecordChangesTableReferences
    extends BaseReferences<_$AppDatabase, $RecordChangesTable, RecordChange> {
  $$RecordChangesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ChildrenTable _childIdTable(_$AppDatabase db) =>
      db.children.createAlias('record_changes__child_id__children__id');

  $$ChildrenTableProcessedTableManager get childId {
    final $_column = $_itemColumn<String>('child_id')!;

    final manager = $$ChildrenTableTableManager(
      $_db,
      $_db.children,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_childIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$RecordChangesTableFilterComposer
    extends Composer<_$AppDatabase, $RecordChangesTable> {
  $$RecordChangesTableFilterComposer({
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

  ColumnFilters<String> get changedTable => $composableBuilder(
    column: $table.changedTable,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recordId => $composableBuilder(
    column: $table.recordId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get changedAt =>
      $composableBuilder(
        column: $table.changedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get author => $composableBuilder(
    column: $table.author,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<
    Map<String, Object?>,
    Map<String, Object>,
    String
  >
  get before => $composableBuilder(
    column: $table.before,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<bool> get fromImport => $composableBuilder(
    column: $table.fromImport,
    builder: (column) => ColumnFilters(column),
  );

  $$ChildrenTableFilterComposer get childId {
    final $$ChildrenTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.childId,
      referencedTable: $db.children,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChildrenTableFilterComposer(
            $db: $db,
            $table: $db.children,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RecordChangesTableOrderingComposer
    extends Composer<_$AppDatabase, $RecordChangesTable> {
  $$RecordChangesTableOrderingComposer({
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

  ColumnOrderings<String> get changedTable => $composableBuilder(
    column: $table.changedTable,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recordId => $composableBuilder(
    column: $table.recordId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get changedAt => $composableBuilder(
    column: $table.changedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get author => $composableBuilder(
    column: $table.author,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get before => $composableBuilder(
    column: $table.before,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get fromImport => $composableBuilder(
    column: $table.fromImport,
    builder: (column) => ColumnOrderings(column),
  );

  $$ChildrenTableOrderingComposer get childId {
    final $$ChildrenTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.childId,
      referencedTable: $db.children,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChildrenTableOrderingComposer(
            $db: $db,
            $table: $db.children,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RecordChangesTableAnnotationComposer
    extends Composer<_$AppDatabase, $RecordChangesTable> {
  $$RecordChangesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get changedTable => $composableBuilder(
    column: $table.changedTable,
    builder: (column) => column,
  );

  GeneratedColumn<String> get recordId =>
      $composableBuilder(column: $table.recordId, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get changedAt =>
      $composableBuilder(column: $table.changedAt, builder: (column) => column);

  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  GeneratedColumn<String> get author =>
      $composableBuilder(column: $table.author, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Map<String, Object?>, String> get before =>
      $composableBuilder(column: $table.before, builder: (column) => column);

  GeneratedColumn<bool> get fromImport => $composableBuilder(
    column: $table.fromImport,
    builder: (column) => column,
  );

  $$ChildrenTableAnnotationComposer get childId {
    final $$ChildrenTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.childId,
      referencedTable: $db.children,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChildrenTableAnnotationComposer(
            $db: $db,
            $table: $db.children,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RecordChangesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RecordChangesTable,
          RecordChange,
          $$RecordChangesTableFilterComposer,
          $$RecordChangesTableOrderingComposer,
          $$RecordChangesTableAnnotationComposer,
          $$RecordChangesTableCreateCompanionBuilder,
          $$RecordChangesTableUpdateCompanionBuilder,
          (RecordChange, $$RecordChangesTableReferences),
          RecordChange,
          PrefetchHooks Function({bool childId})
        > {
  $$RecordChangesTableTableManager(_$AppDatabase db, $RecordChangesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RecordChangesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RecordChangesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RecordChangesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> childId = const Value.absent(),
                Value<String> changedTable = const Value.absent(),
                Value<String> recordId = const Value.absent(),
                Value<DateTime> changedAt = const Value.absent(),
                Value<String> deviceId = const Value.absent(),
                Value<String?> author = const Value.absent(),
                Value<Map<String, Object?>> before = const Value.absent(),
                Value<bool> fromImport = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RecordChangesCompanion(
                id: id,
                childId: childId,
                changedTable: changedTable,
                recordId: recordId,
                changedAt: changedAt,
                deviceId: deviceId,
                author: author,
                before: before,
                fromImport: fromImport,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String childId,
                required String changedTable,
                required String recordId,
                required DateTime changedAt,
                required String deviceId,
                Value<String?> author = const Value.absent(),
                required Map<String, Object?> before,
                Value<bool> fromImport = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RecordChangesCompanion.insert(
                id: id,
                childId: childId,
                changedTable: changedTable,
                recordId: recordId,
                changedAt: changedAt,
                deviceId: deviceId,
                author: author,
                before: before,
                fromImport: fromImport,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RecordChangesTable, RecordChange>(table),
                  $$RecordChangesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({childId = false}) {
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
                    if (childId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.childId,
                        referencedTable: $$RecordChangesTableReferences
                            ._childIdTable(db),
                        referencedColumn: $$RecordChangesTableReferences
                            ._childIdTable(db)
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

typedef $$RecordChangesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RecordChangesTable,
      RecordChange,
      $$RecordChangesTableFilterComposer,
      $$RecordChangesTableOrderingComposer,
      $$RecordChangesTableAnnotationComposer,
      $$RecordChangesTableCreateCompanionBuilder,
      $$RecordChangesTableUpdateCompanionBuilder,
      (RecordChange, $$RecordChangesTableReferences),
      RecordChange,
      PrefetchHooks Function({bool childId})
    >;
typedef $$DeletedChildrenTableCreateCompanionBuilder =
    DeletedChildrenCompanion Function({
      required String id,
      required DateTime deletedAt,
      Value<int> rowid,
    });
typedef $$DeletedChildrenTableUpdateCompanionBuilder =
    DeletedChildrenCompanion Function({
      Value<String> id,
      Value<DateTime> deletedAt,
      Value<int> rowid,
    });

class $$DeletedChildrenTableFilterComposer
    extends Composer<_$AppDatabase, $DeletedChildrenTable> {
  $$DeletedChildrenTableFilterComposer({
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

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get deletedAt =>
      $composableBuilder(
        column: $table.deletedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );
}

class $$DeletedChildrenTableOrderingComposer
    extends Composer<_$AppDatabase, $DeletedChildrenTable> {
  $$DeletedChildrenTableOrderingComposer({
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

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DeletedChildrenTableAnnotationComposer
    extends Composer<_$AppDatabase, $DeletedChildrenTable> {
  $$DeletedChildrenTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$DeletedChildrenTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DeletedChildrenTable,
          DeletedChild,
          $$DeletedChildrenTableFilterComposer,
          $$DeletedChildrenTableOrderingComposer,
          $$DeletedChildrenTableAnnotationComposer,
          $$DeletedChildrenTableCreateCompanionBuilder,
          $$DeletedChildrenTableUpdateCompanionBuilder,
          (
            DeletedChild,
            BaseReferences<_$AppDatabase, $DeletedChildrenTable, DeletedChild>,
          ),
          DeletedChild,
          PrefetchHooks Function()
        > {
  $$DeletedChildrenTableTableManager(
    _$AppDatabase db,
    $DeletedChildrenTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DeletedChildrenTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DeletedChildrenTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DeletedChildrenTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DeletedChildrenCompanion(
                id: id,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime deletedAt,
                Value<int> rowid = const Value.absent(),
              }) => DeletedChildrenCompanion.insert(
                id: id,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DeletedChildrenTable, DeletedChild>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $DeletedChildrenTable,
                    DeletedChild
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DeletedChildrenTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DeletedChildrenTable,
      DeletedChild,
      $$DeletedChildrenTableFilterComposer,
      $$DeletedChildrenTableOrderingComposer,
      $$DeletedChildrenTableAnnotationComposer,
      $$DeletedChildrenTableCreateCompanionBuilder,
      $$DeletedChildrenTableUpdateCompanionBuilder,
      (
        DeletedChild,
        BaseReferences<_$AppDatabase, $DeletedChildrenTable, DeletedChild>,
      ),
      DeletedChild,
      PrefetchHooks Function()
    >;
typedef $$LocalValuesTableCreateCompanionBuilder =
    LocalValuesCompanion Function({
      required String key,
      required String value,
      Value<int> rowid,
    });
typedef $$LocalValuesTableUpdateCompanionBuilder =
    LocalValuesCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<int> rowid,
    });

class $$LocalValuesTableFilterComposer
    extends Composer<_$AppDatabase, $LocalValuesTable> {
  $$LocalValuesTableFilterComposer({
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

class $$LocalValuesTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalValuesTable> {
  $$LocalValuesTableOrderingComposer({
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

class $$LocalValuesTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalValuesTable> {
  $$LocalValuesTableAnnotationComposer({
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

class $$LocalValuesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalValuesTable,
          LocalValue,
          $$LocalValuesTableFilterComposer,
          $$LocalValuesTableOrderingComposer,
          $$LocalValuesTableAnnotationComposer,
          $$LocalValuesTableCreateCompanionBuilder,
          $$LocalValuesTableUpdateCompanionBuilder,
          (
            LocalValue,
            BaseReferences<_$AppDatabase, $LocalValuesTable, LocalValue>,
          ),
          LocalValue,
          PrefetchHooks Function()
        > {
  $$LocalValuesTableTableManager(_$AppDatabase db, $LocalValuesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalValuesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalValuesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalValuesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => LocalValuesCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => LocalValuesCompanion.insert(
                key: key,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LocalValuesTable, LocalValue>(table),
                  BaseReferences<_$AppDatabase, $LocalValuesTable, LocalValue>(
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

typedef $$LocalValuesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalValuesTable,
      LocalValue,
      $$LocalValuesTableFilterComposer,
      $$LocalValuesTableOrderingComposer,
      $$LocalValuesTableAnnotationComposer,
      $$LocalValuesTableCreateCompanionBuilder,
      $$LocalValuesTableUpdateCompanionBuilder,
      (
        LocalValue,
        BaseReferences<_$AppDatabase, $LocalValuesTable, LocalValue>,
      ),
      LocalValue,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ChildrenTableTableManager get children =>
      $$ChildrenTableTableManager(_db, _db.children);
  $$EpisodesTableTableManager get episodes =>
      $$EpisodesTableTableManager(_db, _db.episodes);
  $$EpisodeEventsTableTableManager get episodeEvents =>
      $$EpisodeEventsTableTableManager(_db, _db.episodeEvents);
  $$EpisodePartsTableTableManager get episodeParts =>
      $$EpisodePartsTableTableManager(_db, _db.episodeParts);
  $$PlanItemsTableTableManager get planItems =>
      $$PlanItemsTableTableManager(_db, _db.planItems);
  $$AidGivenTableTableTableManager get aidGivenTable =>
      $$AidGivenTableTableTableManager(_db, _db.aidGivenTable);
  $$DayEntriesTableTableManager get dayEntries =>
      $$DayEntriesTableTableManager(_db, _db.dayEntries);
  $$DayStatesTableTableManager get dayStates =>
      $$DayStatesTableTableManager(_db, _db.dayStates);
  $$ExposuresTableTableManager get exposures =>
      $$ExposuresTableTableManager(_db, _db.exposures);
  $$PlanChangesTableTableManager get planChanges =>
      $$PlanChangesTableTableManager(_db, _db.planChanges);
  $$IntakesTableTableManager get intakes =>
      $$IntakesTableTableManager(_db, _db.intakes);
  $$ObservationsTableTableManager get observations =>
      $$ObservationsTableTableManager(_db, _db.observations);
  $$AttachmentsTableTableManager get attachments =>
      $$AttachmentsTableTableManager(_db, _db.attachments);
  $$RecordChangesTableTableManager get recordChanges =>
      $$RecordChangesTableTableManager(_db, _db.recordChanges);
  $$DeletedChildrenTableTableManager get deletedChildren =>
      $$DeletedChildrenTableTableManager(_db, _db.deletedChildren);
  $$LocalValuesTableTableManager get localValues =>
      $$LocalValuesTableTableManager(_db, _db.localValues);
}
