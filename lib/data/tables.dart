import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

@DataClassName('CreditCard')
class CreditCards extends Table {
  @override
  String get tableName => 'credit_cards';

  IntColumn get id => integer().autoIncrement()();
  TextColumn get guid => text().unique().clientDefault(() => const Uuid().v4())();
  TextColumn get nickname => text()();
  TextColumn get lastFour => text()();
  TextColumn get fullNumber => text().nullable()();
  TextColumn get brand => text()();
  IntColumn get expiryMonth => integer().nullable()();
  IntColumn get expiryYear => integer().nullable()();
  TextColumn get notes => text().withDefault(const Constant(''))();
  BoolColumn get isDemo => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
}

@DataClassName('StaticIp')
class StaticIps extends Table {
  @override
  String get tableName => 'static_ips';

  IntColumn get id => integer().autoIncrement()();
  TextColumn get guid => text().unique().clientDefault(() => const Uuid().v4())();
  TextColumn get address => text()();
  IntColumn get port => integer().nullable()();
  TextColumn get username => text().withDefault(const Constant(''))();
  TextColumn get password => text().withDefault(const Constant(''))();
  TextColumn get provider => text().withDefault(const Constant(''))();
  TextColumn get region => text().withDefault(const Constant(''))();
  TextColumn get openedOn => text().nullable()(); // yyyy-MM-dd
  TextColumn get expiryDate => text().nullable()();
  RealColumn get fee => real().nullable()();
  TextColumn get currency => text().withDefault(const Constant('USD'))();
  TextColumn get billingCycle => text().withDefault(const Constant('yearly'))();
  IntColumn get serverId => integer().nullable().references(
    Servers,
    #id,
    onDelete: KeyAction.setNull,
  )();
  IntColumn get domainId => integer().nullable().references(
    Domains,
    #id,
    onDelete: KeyAction.setNull,
  )();
  TextColumn get linkedEmail => text().withDefault(const Constant(''))();
  /// 套餐或线路类型，仅详情展示。
  TextColumn get planType => text().withDefault(const Constant(''))();
  /// 如 20 Mbps，列表次行与详情展示。
  TextColumn get bandwidth => text().withDefault(const Constant(''))();
  /// 如 HTTP、SOCKS5，仅详情展示。
  TextColumn get protocol => text().withDefault(const Constant(''))();
  TextColumn get notes => text().withDefault(const Constant(''))();
  BoolColumn get isDemo => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
}

@DataClassName('Server')
class Servers extends Table {
  @override
  String get tableName => 'servers';

  IntColumn get id => integer().autoIncrement()();
  TextColumn get guid => text().unique().clientDefault(() => const Uuid().v4())();
  TextColumn get name => text()();
  TextColumn get provider => text().withDefault(const Constant(''))();
  TextColumn get primaryIp => text().withDefault(const Constant(''))();
  TextColumn get region => text().withDefault(const Constant(''))();
  TextColumn get specs => text().withDefault(const Constant(''))();
  TextColumn get panelUrl => text().nullable()();
  TextColumn get openedOn => text().nullable()();
  TextColumn get expiryDate => text().nullable()();
  RealColumn get fee => real().nullable()();
  TextColumn get currency => text().withDefault(const Constant('USD'))();
  TextColumn get billingCycle => text().withDefault(const Constant('yearly'))();
  TextColumn get notes => text().withDefault(const Constant(''))();
  BoolColumn get isDemo => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
}

@DataClassName('DeployedApp')
class DeployedApps extends Table {
  @override
  String get tableName => 'deployed_apps';

  IntColumn get id => integer().autoIncrement()();
  TextColumn get guid => text().unique().clientDefault(() => const Uuid().v4())();
  IntColumn get serverId =>
      integer().references(Servers, #id, onDelete: KeyAction.cascade)();
  TextColumn get name => text()();
  TextColumn get url => text().nullable()();
  TextColumn get description => text().withDefault(const Constant(''))();
  TextColumn get expiryDate => text().nullable()();
  RealColumn get fee => real().nullable()();
  TextColumn get currency => text().nullable()();
  TextColumn get billingCycle => text().nullable()();
  TextColumn get notes => text().withDefault(const Constant(''))();
  BoolColumn get isDemo => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
}

@DataClassName('Domain')
class Domains extends Table {
  @override
  String get tableName => 'domains';

  IntColumn get id => integer().autoIncrement()();
  TextColumn get guid => text().unique().clientDefault(() => const Uuid().v4())();
  TextColumn get name => text()();
  TextColumn get registrar => text().withDefault(const Constant(''))();
  TextColumn get openedOn => text().nullable()();
  TextColumn get expiryDate => text().nullable()();
  RealColumn get fee => real().nullable()();
  TextColumn get currency => text().withDefault(const Constant('USD'))();
  TextColumn get billingCycle => text().withDefault(const Constant('yearly'))();
  IntColumn get creditCardId => integer().nullable().references(
    CreditCards,
    #id,
    onDelete: KeyAction.setNull,
  )();
  IntColumn get staticIpId => integer().nullable().references(
    StaticIps,
    #id,
    onDelete: KeyAction.setNull,
  )();
  TextColumn get nameservers => text().withDefault(const Constant('[]'))();
  TextColumn get mailInboxUrl => text().nullable()();
  TextColumn get mailboxEmails => text().withDefault(const Constant('[]'))();
  TextColumn get mailNotes => text().withDefault(const Constant(''))();
  TextColumn get registryStatus => text().withDefault(const Constant(''))();
  /// 已知邮箱的邀请日，键是小写邮箱，值是 yyyy-MM-dd。不是团队归属。
  TextColumn get mailboxInvites => text().withDefault(const Constant('{}'))();
  TextColumn get notes => text().withDefault(const Constant(''))();
  BoolColumn get isDemo => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
}

@DataClassName('ClaudeTeam')
class ClaudeTeams extends Table {
  @override
  String get tableName => 'claude_teams';

  IntColumn get id => integer().autoIncrement()();
  TextColumn get guid => text().unique().clientDefault(() => const Uuid().v4())();
  TextColumn get account => text()();
  IntColumn get seatCount => integer().withDefault(const Constant(1))();
  /// JSON 数组，元素为可选邮箱；已填数量可以少于席位数。
  TextColumn get seatEmails => text().withDefault(const Constant('[]'))();
  IntColumn get creditCardId => integer().nullable().references(
    CreditCards,
    #id,
    onDelete: KeyAction.setNull,
  )();
  TextColumn get cardNumberOverride => text().nullable()();
  TextColumn get openedOn => text().nullable()();
  IntColumn get domainId => integer().nullable().references(
    Domains,
    #id,
    onDelete: KeyAction.setNull,
  )();
  IntColumn get staticIpId => integer().nullable().references(
    StaticIps,
    #id,
    onDelete: KeyAction.setNull,
  )();
  RealColumn get fee => real().nullable()();
  TextColumn get currency => text().withDefault(const Constant('USD'))();
  TextColumn get expiryDate => text().nullable()();
  TextColumn get billingCycle =>
      text().withDefault(const Constant('monthly'))();
  TextColumn get notes => text().withDefault(const Constant(''))();
  TextColumn get status => text().withDefault(const Constant('active'))();
  /// 我的子号：以成员身份加入、管理员不在本应用管理。
  BoolColumn get isJoinedSeat => boolean().withDefault(const Constant(false))();
  /// 席位邮箱 → 邀请日（yyyy-MM-dd）。只注解 seatEmails 里的成员，不另建记录。
  TextColumn get seatInvitedAt => text().withDefault(const Constant('{}'))();
  /// 外部成员这条记录自己的邀请日。
  TextColumn get invitedAt => text().nullable()();
  /// 备注里提到、但还没确认为席位的邮箱的邀请日。不表示属于这个管理员。
  TextColumn get notedMemberInvites => text().withDefault(const Constant('{}'))();
  /// 工作区名称；子号用这个辨识加入的团队，管理员账户可留空。
  TextColumn get workspaceName => text().withDefault(const Constant(''))();
  IntColumn get premiumSeatCount => integer().withDefault(const Constant(0))();
  IntColumn get standardSeatCount => integer().withDefault(const Constant(0))();
  BoolColumn get isDemo => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
}


@DataClassName('Subscription')
class Subscriptions extends Table {
  @override
  String get tableName => 'subscriptions';

  IntColumn get id => integer().autoIncrement()();
  TextColumn get guid => text().unique().clientDefault(() => const Uuid().v4())();
  TextColumn get name => text()();
  TextColumn get account => text().withDefault(const Constant(''))();
  IntColumn get creditCardId => integer().nullable().references(
    CreditCards,
    #id,
    onDelete: KeyAction.setNull,
  )();
  RealColumn get fee => real().nullable()();
  TextColumn get currency => text().withDefault(const Constant('USD'))();
  TextColumn get billingCycle =>
      text().withDefault(const Constant('monthly'))();
  TextColumn get expiryDate => text().nullable()();
  TextColumn get notes => text().withDefault(const Constant(''))();
  TextColumn get status => text().withDefault(const Constant('active'))();
  BoolColumn get isDemo => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
}

@DataClassName('LedgerEntry')
class LedgerEntries extends Table {
  @override
  String get tableName => 'ledger_entries';

  IntColumn get id => integer().autoIncrement()();
  TextColumn get guid => text().unique().clientDefault(() => const Uuid().v4())();
  TextColumn get type => text()(); // income / expense
  RealColumn get amount => real()();
  TextColumn get currency => text().withDefault(const Constant('USD'))();
  TextColumn get date => text()(); // yyyy-MM-dd
  TextColumn get category => text().withDefault(const Constant(''))();
  TextColumn get linkedType => text().nullable()();
  IntColumn get linkedId => integer().nullable()();
  TextColumn get notes => text().withDefault(const Constant(''))();
  BoolColumn get autoGenerated =>
      boolean().withDefault(const Constant(false))();
  /// recurring / oneOff
  TextColumn get cadence => text().withDefault(const Constant('recurring'))();
  /// 估算不计入盈亏正账。
  BoolColumn get isEstimate => boolean().withDefault(const Constant(false))();
  BoolColumn get isDemo => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
}



@DataClassName('LedgerCategory')
class LedgerCategoriesTable extends Table {
  @override
  String get tableName => 'ledger_categories';

  IntColumn get id => integer().autoIncrement()();
  TextColumn get guid => text().unique().clientDefault(() => const Uuid().v4())();
  TextColumn get name => text()();
  /// expense / income / both
  TextColumn get appliesTo => text().withDefault(const Constant('both'))();
  BoolColumn get isPreset => boolean().withDefault(const Constant(false))();
  BoolColumn get isDisabled => boolean().withDefault(const Constant(false))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
}

@DataClassName('SyncTombstone')
class SyncTombstones extends Table {
  @override
  String get tableName => 'sync_tombstones';

  TextColumn get guid => text()();
  TextColumn get entityType => text()();
  DateTimeColumn get deletedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {guid};
}
