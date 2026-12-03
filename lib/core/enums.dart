/// Shared domain enums used across the data and UI layers.
library;

enum MoneyCurrency {
  usd,
  jpy,
  cny,
  cad;

  String get code => name.toUpperCase();

  String get label => switch (this) {
    MoneyCurrency.usd => '美元 USD',
    MoneyCurrency.jpy => '日元 JPY',
    MoneyCurrency.cny => '人民币 CNY',
    MoneyCurrency.cad => '加元 CAD',
  };

  String get shortLabel => code;

  String get symbol => switch (this) {
    MoneyCurrency.usd => 'US\$',
    MoneyCurrency.jpy => 'JP¥',
    MoneyCurrency.cny => 'CN¥',
    MoneyCurrency.cad => 'CA\$',
  };

  int get decimals => this == MoneyCurrency.jpy ? 0 : 2;

  static MoneyCurrency fromCode(String? raw) {
    final code = (raw ?? 'USD')
        .trim()
        .replaceAll(RegExp(r'''[\s'"‘’“”]'''), '')
        .toUpperCase();
    return MoneyCurrency.values.firstWhere(
      (e) => e.code == code,
      orElse: () => MoneyCurrency.usd,
    );
  }
}

enum BillingCycle {
  monthly,
  every30Days,
  quarterly,
  semiAnnual,
  yearly,
  biennial,
  triennial;

  String get label => switch (this) {
    BillingCycle.monthly => '每月',
    BillingCycle.every30Days => '每 30 天',
    BillingCycle.quarterly => '每季度',
    BillingCycle.semiAnnual => '每半年',
    BillingCycle.yearly => '每年',
    BillingCycle.biennial => '每两年',
    BillingCycle.triennial => '每三年',
  };

  /// Calendar-month length for month-based cycles. Not used for [every30Days]
  /// period math; prefer [fixedDays] and [periodsPerYear].
  int get months => switch (this) {
    BillingCycle.monthly => 1,
    BillingCycle.every30Days => 1,
    BillingCycle.quarterly => 3,
    BillingCycle.semiAnnual => 6,
    BillingCycle.yearly => 12,
    BillingCycle.biennial => 24,
    BillingCycle.triennial => 36,
  };

  /// Fixed day length when the cycle is counted in days, otherwise null.
  int? get fixedDays => switch (this) {
    BillingCycle.every30Days => 30,
    _ => null,
  };

  double get periodsPerYear =>
      fixedDays == null ? 12 / months : 365 / fixedDays!;

  /// Convert a period fee into an approximate monthly equivalent.
  double monthlyEquivalent(double fee) => fee * periodsPerYear / 12;

  static BillingCycle fromName(String? raw) {
    return BillingCycle.values.firstWhere(
      (e) => e.name == raw,
      orElse: () => BillingCycle.yearly,
    );
  }
}

enum LedgerType {
  income,
  expense;

  String get label => this == LedgerType.income ? '收入' : '支出';

  static LedgerType fromName(String? raw) {
    return raw == 'income' ? LedgerType.income : LedgerType.expense;
  }
}

enum TeamStatus {
  active,
  expired,
  disabled;

  String get label => switch (this) {
    TeamStatus.active => '正在使用',
    TeamStatus.expired => '已过期',
    TeamStatus.disabled => '已停用',
  };

  static TeamStatus fromName(String? raw) {
    return TeamStatus.values.firstWhere(
      (e) => e.name == raw,
      orElse: () => TeamStatus.active,
    );
  }
}

enum CardBrand {
  visa,
  mastercard,
  amex,
  unionpay,
  jcb,
  discover,
  other;

  String get label => switch (this) {
    CardBrand.visa => 'Visa',
    CardBrand.mastercard => 'Mastercard',
    CardBrand.amex => 'American Express',
    CardBrand.unionpay => '银联 UnionPay',
    CardBrand.jcb => 'JCB',
    CardBrand.discover => 'Discover',
    CardBrand.other => '其他',
  };

  static CardBrand fromName(String? raw) {
    return CardBrand.values.firstWhere(
      (e) => e.name == raw,
      orElse: () => CardBrand.other,
    );
  }

  /// Best-effort brand detection from a PAN (digits only).
  static CardBrand detect(String digits) {
    if (digits.startsWith('4')) return CardBrand.visa;
    if (digits.startsWith('34') || digits.startsWith('37')) {
      return CardBrand.amex;
    }
    if (digits.startsWith('35')) return CardBrand.jcb;
    if (digits.startsWith('62')) return CardBrand.unionpay;
    if (digits.startsWith('6011') ||
        digits.startsWith('65') ||
        digits.startsWith('644') ||
        digits.startsWith('645') ||
        digits.startsWith('646') ||
        digits.startsWith('647') ||
        digits.startsWith('648') ||
        digits.startsWith('649')) {
      return CardBrand.discover;
    }
    final two = int.tryParse(digits.length >= 2 ? digits.substring(0, 2) : '');
    if (two != null && two >= 51 && two <= 55) return CardBrand.mastercard;
    final four = int.tryParse(digits.length >= 4 ? digits.substring(0, 4) : '');
    if (four != null && four >= 2221 && four <= 2720) {
      return CardBrand.mastercard;
    }
    return CardBrand.other;
  }
}

enum ResourceType {
  creditCard,
  domain,
  staticIp,
  server,
  deployedApp,
  claudeTeam,
  subscription;

  String get label => switch (this) {
    ResourceType.creditCard => '信用卡',
    ResourceType.domain => '域名',
    ResourceType.staticIp => '静态 IP',
    ResourceType.server => '服务器',
    ResourceType.deployedApp => '部署应用',
    ResourceType.claudeTeam => '团队',
    ResourceType.subscription => '订阅',
  };

  String get labelPlural => switch (this) {
    ResourceType.creditCard => '信用卡',
    ResourceType.domain => '域名',
    ResourceType.staticIp => '静态 IP',
    ResourceType.server => '服务器',
    ResourceType.deployedApp => '部署应用',
    ResourceType.claudeTeam => '团队',
    ResourceType.subscription => '订阅',
  };

  static ResourceType? fromName(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    for (final e in ResourceType.values) {
      if (e.name == raw) return e;
    }
    return null;
  }
}

enum ExpiryLevel {
  expired,
  within7,
  within15,
  within30,
  within60,
  ok,
  none;

  String get label => switch (this) {
    ExpiryLevel.expired => '已过期',
    ExpiryLevel.within7 => '7 天内到期',
    ExpiryLevel.within15 => '15 天内到期',
    ExpiryLevel.within30 => '30 天内到期',
    ExpiryLevel.within60 => '60 天内到期',
    ExpiryLevel.ok => '正常',
    ExpiryLevel.none => '无到期日',
  };

  bool get isAttention =>
      this == ExpiryLevel.expired ||
      this == ExpiryLevel.within7 ||
      this == ExpiryLevel.within15 ||
      this == ExpiryLevel.within30;
}

/// How a ledger entry is recorded: a recurring subscription or a one-off amount.
enum LedgerCadence {
  recurring,
  oneOff;

  String get label => this == LedgerCadence.recurring ? '周期性' : '按笔';

  static LedgerCadence fromName(String? raw) {
    return raw == 'oneOff' ? LedgerCadence.oneOff : LedgerCadence.recurring;
  }
}

/// Whether a category applies to expenses, income, or both.
enum CategoryApplies {
  expense,
  income,
  both;

  String get label => switch (this) {
    CategoryApplies.expense => '支出',
    CategoryApplies.income => '收入',
    CategoryApplies.both => '支出和收入',
  };

  static CategoryApplies fromName(String? raw) {
    return CategoryApplies.values.firstWhere(
      (e) => e.name == raw,
      orElse: () => CategoryApplies.both,
    );
  }

  bool matches(LedgerType type) {
    return this == CategoryApplies.both ||
        (type == LedgerType.expense && this == CategoryApplies.expense) ||
        (type == LedgerType.income && this == CategoryApplies.income);
  }
}

/// Built-in ledger categories. Users may also create custom ones.
class LedgerCategories {
  static const teamSeat = '团队席位';
  static const software = '软件订阅';
  static const server = '服务器';
  static const domain = '域名';
  static const staticIp = '静态 IP';
  static const purchase = '采购';
  static const fee = '手续费';
  static const otherExpense = '其它支出';

  static const seatIncome = '席位回款';
  static const subscriptionIncome = '订阅回款';
  static const oneOffIncome = '一次性回款';
  static const refund = '退款';
  static const otherIncome = '其它收入';

  /// Backward-compatible alias used by renewal recording.
  static const renewal = teamSeat;

  static const expenses = <String>[
    teamSeat,
    software,
    server,
    domain,
    staticIp,
    purchase,
    fee,
    otherExpense,
  ];

  static const incomes = <String>[
    seatIncome,
    subscriptionIncome,
    oneOffIncome,
    refund,
    otherIncome,
  ];

  static const expenseApplies = <String, CategoryApplies>{
    teamSeat: CategoryApplies.expense,
    software: CategoryApplies.expense,
    server: CategoryApplies.expense,
    domain: CategoryApplies.expense,
    staticIp: CategoryApplies.expense,
    purchase: CategoryApplies.expense,
    fee: CategoryApplies.expense,
    otherExpense: CategoryApplies.expense,
    seatIncome: CategoryApplies.income,
    subscriptionIncome: CategoryApplies.income,
    oneOffIncome: CategoryApplies.income,
    refund: CategoryApplies.income,
    otherIncome: CategoryApplies.income,
  };

  static List<String> forType(LedgerType type) =>
      type == LedgerType.income ? incomes : expenses;

  static String forRenewal(ResourceType? type) {
    return switch (type) {
      ResourceType.claudeTeam => teamSeat,
      ResourceType.subscription => software,
      ResourceType.server => server,
      ResourceType.domain => domain,
      ResourceType.staticIp => staticIp,
      _ => otherExpense,
    };
  }

  /// Map pre-1.5 category names onto the new presets when possible.
  static String migrateLegacy(String raw) {
    final name = raw.trim();
    return switch (name) {
      '续费开支' => teamSeat,
      '新购' || '升级扩容' => purchase,
      '订阅' => software,
      '税费' => fee,
      '其他支出' => otherExpense,
      '客户收款' || '合同款项' => oneOffIncome,
      '报销退款' => refund,
      '其他收入' => otherIncome,
      _ => name,
    };
  }

  static const legacyMap = <String, String>{
    '续费开支': teamSeat,
    '新购': purchase,
    '升级扩容': purchase,
    '订阅': software,
    '税费': fee,
    '其他支出': otherExpense,
    '客户收款': oneOffIncome,
    '合同款项': oneOffIncome,
    '报销退款': refund,
    '其他收入': otherIncome,
  };
}
