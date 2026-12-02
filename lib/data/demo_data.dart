import '../core/dates.dart';
import '../core/enums.dart';
import 'repository.dart';

/// Seed a realistic (fictional) working set for first-time exploration.
Future<void> loadDemoData(StewardRepository repo, {DateTime? now}) async {
  final origin = dateOnly(now ?? DateTime.now());
  String d(int days) => formatIso(origin.add(Duration(days: days)));
  String monthsAgo(int months) => formatIso(addMonths(origin, -months));

  final usCard = await repo.addCreditCard(
    nickname: '美国日常卡',
    fullNumber: '4242424242424242',
    brand: CardBrand.visa,
    expiryMonth: 8,
    expiryYear: origin.year + 3,
    notes: '主要用于开通 Claude Team 和买域名。',
    isDemo: true,
  );
  final jpCard = await repo.addCreditCard(
    nickname: '日本 JCB',
    fullNumber: '3530111333300000',
    brand: CardBrand.jcb,
    expiryMonth: 12,
    expiryYear: origin.year + 2,
    notes: '日本订阅和服务器续费用。',
    isDemo: true,
  );

  final tokyoServer = await repo.addServer(
    name: '东京主节点',
    provider: 'Vultr',
    primaryIp: '203.0.113.20',
    region: 'Tokyo, Japan',
    specs: '4 vCPU / 8 GB / 160 GB NVMe',
    panelUrl: 'https://my.vultr.com',
    openedOn: monthsAgo(14),
    expiryDate: d(11),
    fee: 48,
    currency: MoneyCurrency.usd,
    billingCycle: BillingCycle.monthly,
    notes: '跑自己的应用和反向代理。',
    isDemo: true,
  );
  final oregonServer = await repo.addServer(
    name: '俄勒冈备用',
    provider: 'Hetzner',
    primaryIp: '198.51.100.77',
    region: 'Hillsboro, US',
    specs: '2 vCPU / 4 GB / 80 GB',
    openedOn: monthsAgo(8),
    expiryDate: d(48),
    fee: 199,
    currency: MoneyCurrency.usd,
    billingCycle: BillingCycle.yearly,
    notes: '备份与低频服务。',
    isDemo: true,
  );

  await repo.addDeployedApp(
    serverId: tokyoServer,
    name: '客户合同门户',
    url: 'https://contracts.nami-studio.net',
    description: '给客户看合同进度的小站',
    expiryDate: d(22),
    fee: 29,
    currency: MoneyCurrency.usd,
    billingCycle: BillingCycle.yearly,
    notes: 'SSL 证书和主题授权一起到期。',
    isDemo: true,
  );
  await repo.addDeployedApp(
    serverId: tokyoServer,
    name: '个人主页',
    url: 'https://nami-studio.net',
    description: '作品集',
    isDemo: true,
  );
  await repo.addDeployedApp(
    serverId: oregonServer,
    name: '备份同步',
    url: 'https://backup.nami-studio.net',
    description: 'restic 仓库入口',
    isDemo: true,
  );

  await repo.addStaticIp(
    address: '203.0.113.20',
    provider: 'Vultr',
    region: 'Tokyo',
    openedOn: monthsAgo(14),
    expiryDate: d(11),
    fee: 3,
    currency: MoneyCurrency.usd,
    billingCycle: BillingCycle.monthly,
    serverId: tokyoServer,
    notes: '绑在东京主节点上。',
    isDemo: true,
  );
  final ipUs = await repo.addStaticIp(
    address: '198.51.100.88',
    provider: 'RackNerd',
    region: 'Los Angeles',
    openedOn: monthsAgo(5),
    expiryDate: d(4),
    fee: 36,
    currency: MoneyCurrency.usd,
    billingCycle: BillingCycle.yearly,
    notes: '给 nami-studio.net 这套 Claude Team 用。',
    isDemo: true,
  );
  await repo.addStaticIp(
    address: '192.0.2.15',
    provider: 'Cloudie',
    region: 'Osaka',
    openedOn: monthsAgo(2),
    expiryDate: d(70),
    fee: 800,
    currency: MoneyCurrency.jpy,
    billingCycle: BillingCycle.monthly,
    notes: '尚未绑定账号，先占着。',
    isDemo: true,
  );

  final domainNami = await repo.addDomain(
    name: 'nami-studio.net',
    registrar: 'Cloudflare',
    openedOn: monthsAgo(16),
    expiryDate: d(18),
    fee: 10.44,
    currency: MoneyCurrency.usd,
    billingCycle: BillingCycle.yearly,
    creditCardId: usCard,
    staticIpId: ipUs,
    notes: '开通 Claude Team 的主域名。',
    isDemo: true,
  );
  final domainKaze = await repo.addDomain(
    name: 'kaze-lab.jp',
    registrar: 'お名前.com',
    openedOn: monthsAgo(10),
    expiryDate: d(-3),
    fee: 1580,
    currency: MoneyCurrency.jpy,
    billingCycle: BillingCycle.yearly,
    creditCardId: jpCard,
    notes: '已过期，需要尽快续上。',
    isDemo: true,
  );
  await repo.addDomain(
    name: 'studio-nova.com',
    registrar: 'Namecheap',
    openedOn: monthsAgo(6),
    expiryDate: d(200),
    fee: 12.98,
    currency: MoneyCurrency.usd,
    billingCycle: BillingCycle.yearly,
    creditCardId: usCard,
    notes: '备用，还没配 Team。',
    isDemo: true,
  );

  await repo.addClaudeTeam(
    account: 'team@nami-studio.net',
    seatCount: 5,
    seatEmails: const [
      'team@nami-studio.net',
      'aya@nami-studio.net',
      'ken@nami-studio.net',
    ],
    creditCardId: usCard,
    openedOn: monthsAgo(4),
    domainId: domainNami,
    staticIpId: ipUs,
    fee: 150,
    currency: MoneyCurrency.usd,
    expiryDate: d(6),
    billingCycle: BillingCycle.monthly,
    notes: '主力 Team，5 个席位。',
    status: TeamStatus.active,
    isDemo: true,
  );
  await repo.addClaudeTeam(
    account: 'hello@kaze-lab.jp',
    seatCount: 2,
    seatEmails: const ['hello@kaze-lab.jp'],
    creditCardId: jpCard,
    openedOn: monthsAgo(10),
    domainId: domainKaze,
    fee: 30,
    currency: MoneyCurrency.usd,
    expiryDate: d(-3),
    billingCycle: BillingCycle.monthly,
    notes: '跟着域名一起过期了。',
    status: TeamStatus.expired,
    isDemo: true,
  );

  Future<void> expense({
    required double amount,
    required MoneyCurrency currency,
    required int daysAgo,
    required String category,
    ResourceType? type,
    int? id,
    String notes = '',
  }) {
    return repo.addLedgerEntry(
      type: LedgerType.expense,
      amount: amount,
      currency: currency,
      date: d(-daysAgo),
      category: category,
      linkedType: type,
      linkedId: id,
      notes: notes,
      autoGenerated: notes.startsWith('续费') || notes.startsWith('开通') || notes.startsWith('购买'),
      isDemo: true,
    );
  }

  await expense(
    amount: 150,
    currency: MoneyCurrency.usd,
    daysAgo: 24,
    category: LedgerCategories.renewal,
    type: ResourceType.claudeTeam,
    notes: '续费 Claude Team team@nami-studio.net',
  );
  await expense(
    amount: 48,
    currency: MoneyCurrency.usd,
    daysAgo: 19,
    category: LedgerCategories.renewal,
    type: ResourceType.server,
    id: tokyoServer,
    notes: '续费东京主节点',
  );
  await expense(
    amount: 10.44,
    currency: MoneyCurrency.usd,
    daysAgo: 40,
    category: LedgerCategories.renewal,
    type: ResourceType.domain,
    id: domainNami,
    notes: '续费 nami-studio.net',
  );
  await expense(
    amount: 36,
    currency: MoneyCurrency.usd,
    daysAgo: 5,
    category: LedgerCategories.purchase,
    type: ResourceType.staticIp,
    id: ipUs,
    notes: '购买洛杉矶静态 IP',
  );
  await repo.addLedgerEntry(
    type: LedgerType.income,
    amount: 4800,
    currency: MoneyCurrency.usd,
    date: d(-12),
    category: '客户收款',
    notes: 'A 客户合同第二期',
    isDemo: true,
  );
  await repo.addLedgerEntry(
    type: LedgerType.income,
    amount: 320000,
    currency: MoneyCurrency.jpy,
    date: d(-28),
    category: '客户收款',
    notes: 'B 客户维护费',
    isDemo: true,
  );
  await expense(
    amount: 800,
    currency: MoneyCurrency.jpy,
    daysAgo: 15,
    category: LedgerCategories.renewal,
    type: ResourceType.staticIp,
    notes: '大阪 IP 月租',
  );
}
