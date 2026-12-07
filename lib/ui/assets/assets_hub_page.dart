import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/dates.dart';
import '../../core/enums.dart';
import '../../core/fx.dart';
import '../../core/seats.dart';
import '../../data/repository.dart';
import '../../providers.dart';
import '../../theme/app_theme.dart';
import '../widgets/add_menu.dart';
import '../widgets/empty_state.dart';
import '../widgets/placeholders.dart';
import '../widgets/resource_card.dart';
import '../widgets/resource_tile.dart';
import '../widgets/section_header.dart';

class AssetsHubPage extends ConsumerStatefulWidget {
  const AssetsHubPage({super.key});

  @override
  ConsumerState<AssetsHubPage> createState() => _AssetsHubPageState();
}

class _AssetsHubPageState extends ConsumerState<AssetsHubPage> {
  final _search = TextEditingController();
  var _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final snap = ref.watch(snapshotProvider);
    final settings = ref.watch(settingsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('帐盘'), actions: addTextAction(context)),
      body: snap.when(
        loading: () => const ListPlaceholder(),
        error: (e, _) => Center(child: Text('加载失败：$e')),
        data: (data) =>
            _body(context, data, settings.displayCurrency, settings.fxTable),
      ),
    );
  }

  Widget _body(
    BuildContext context,
    InventorySnapshot data,
    MoneyCurrency display,
    FxTable fx,
  ) {
    final q = _query.trim().toLowerCase();
    final hits = q.isEmpty ? const <_Hit>[] : _searchAll(data, q);
    final wide = MediaQuery.sizeOf(context).width >= kMediumBreakpoint;
    return ListView(
      padding: EdgeInsets.fromLTRB(wide ? 28 : 16, 12, wide ? 28 : 16, 40),
      children: [
        SearchBox(
          controller: _search,
          hint: '搜索管理员账户、席位、服务器、域名…',
          onChanged: (v) => setState(() => _query = v),
        ),
        const SizedBox(height: 16),
        if (q.isNotEmpty) ...[
          SectionHeader('搜索结果', trailing: Text('${hits.length} 条')),
          if (hits.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Text('没有匹配的记录。'),
            )
          else
            AdaptiveResourceCollection(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              items: [
                for (final h in hits)
                  ResourceCardData(
                    title: h.title,
                    subtitle: h.subtitle,
                    expiry: h.expiry,
                    onTap: () => context.push(h.path),
                  ),
              ],
            ),
        ] else ...[
          SectionHeader(
            '我管理的团队',
            trailing: TextButton(
              onPressed: () => context.push('/teams'),
              child: const Text('查看全部'),
            ),
          ),
          if (data.managedTeams.isEmpty)
            EmptyState(
              icon: Icons.groups_outlined,
              title: '还没有管理员账户。有收据的账户可以在这里添加',
              message: '',
              actionLabel: '添加管理员账户',
              onAction: () => context.push('/teams/new'),
            )
          else
            AdaptiveResourceCollection(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              items: [
                for (final e in data.managedTeams.take(5))
                  ResourceCardData(
                    title: e.account,
                    subtitle: organizationSeatSummary(
                      seatCount: e.seatCount,
                      premiumSeatCount: e.premiumSeatCount,
                      standardSeatCount: e.standardSeatCount,
                    ),
                    expiry: resolvedExpiry(
                      expiryDate: e.expiryDate,
                      openedOn: e.openedOn,
                      billingCycle: e.billingCycle,
                    ),
                    fee: e.fee,
                    currency: MoneyCurrency.fromCode(e.currency),
                    display: display,
                    fx: fx,
                    onTap: () => context.push('/teams/${e.id}'),
                  ),
              ],
            ),
          const SizedBox(height: 16),
          _HubGrid(
            items: [
              _HubLink(
                '我加入的席位',
                data.joinedSeats.length,
                '/joined',
                Icons.person_outline,
              ),
              _HubLink(
                '服务器',
                data.servers.length,
                '/servers',
                Icons.dns_outlined,
              ),
              _HubLink(
                '域名',
                data.domains.length,
                '/domains',
                Icons.language_outlined,
              ),
              _HubLink('静态 IP', data.ips.length, '/ips', Icons.router_outlined),
              _HubLink(
                '订阅',
                data.subscriptions.length,
                '/subscriptions',
                Icons.subscriptions_outlined,
              ),
              _HubLink(
                '信用卡',
                data.cards.length,
                '/cards',
                Icons.credit_card_outlined,
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _HubLink {
  const _HubLink(this.title, this.count, this.path, this.icon);
  final String title;
  final int count;
  final String path;
  final IconData icon;
}

class _HubGrid extends StatelessWidget {
  const _HubGrid({required this.items});
  final List<_HubLink> items;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= kMediumBreakpoint;
        return GridView.count(
          crossAxisCount: wide ? 3 : 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: wide ? 2.7 : 1.65,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          children: [
            for (final item in items)
              Card(
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => context.push(item.path),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: wide
                        ? Row(
                            children: [
                              Container(
                                width: 38,
                                height: 38,
                                decoration: BoxDecoration(
                                  color: colors.tint,
                                  borderRadius: BorderRadius.circular(
                                    AppStyle.of(context).radiusMd,
                                  ),
                                ),
                                child: Icon(
                                  item.icon,
                                  color: colors.ink,
                                  size: 21,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  item.title,
                                  style: Theme.of(context).textTheme.labelLarge,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                '${item.count}',
                                style: Theme.of(context).textTheme.titleLarge
                                    ?.copyWith(fontFeatures: kTabularFigures),
                              ),
                            ],
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 38,
                                    height: 38,
                                    decoration: BoxDecoration(
                                      color: colors.tint,
                                      borderRadius: BorderRadius.circular(
                                        AppStyle.of(context).radiusMd,
                                      ),
                                    ),
                                    child: Icon(
                                      item.icon,
                                      color: colors.ink,
                                      size: 21,
                                    ),
                                  ),
                                  const Spacer(),
                                  Text(
                                    '${item.count}',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleLarge
                                        ?.copyWith(
                                          fontFeatures: kTabularFigures,
                                        ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                item.title,
                                style: Theme.of(context).textTheme.labelLarge,
                                maxLines: 1,
                                softWrap: false,
                              ),
                            ],
                          ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _Hit {
  const _Hit(this.title, this.subtitle, this.expiry, this.path);
  final String title;
  final String subtitle;
  final DateTime? expiry;
  final String path;
}

List<_Hit> _searchAll(InventorySnapshot data, String q) {
  bool hit(List<String?> parts) =>
      parts.any((p) => (p ?? '').toLowerCase().contains(q));
  final out = <_Hit>[];
  for (final e in data.managedTeams) {
    if (hit([e.account, e.workspaceName, e.notes])) {
      out.add(
        _Hit(
          e.account,
          '团队',
          resolvedExpiry(
            expiryDate: e.expiryDate,
            openedOn: e.openedOn,
            billingCycle: e.billingCycle,
          ),
          '/teams/${e.id}',
        ),
      );
    }
  }
  for (final e in data.joinedSeats) {
    final name = e.workspaceName.trim().isEmpty ? e.account : e.workspaceName;
    if (hit([e.account, e.workspaceName, e.notes])) {
      out.add(
        _Hit(
          name,
          '加入的席位',
          resolvedExpiry(
            expiryDate: e.expiryDate,
            openedOn: e.openedOn,
            billingCycle: e.billingCycle,
          ),
          '/joined/${e.id}',
        ),
      );
    }
  }
  for (final e in data.domains) {
    if (hit([e.name, e.registrar, e.notes])) {
      out.add(
        _Hit(
          e.name,
          '域名',
          resolvedExpiry(
            expiryDate: e.expiryDate,
            openedOn: e.openedOn,
            billingCycle: e.billingCycle,
          ),
          '/domains/${e.id}',
        ),
      );
    }
  }
  for (final e in data.servers) {
    if (hit([e.name, e.provider, e.primaryIp, e.region, e.notes])) {
      out.add(
        _Hit(
          e.name,
          '服务器',
          resolvedExpiry(
            expiryDate: e.expiryDate,
            openedOn: e.openedOn,
            billingCycle: e.billingCycle,
          ),
          '/servers/${e.id}',
        ),
      );
    }
  }
  for (final e in data.ips) {
    if (hit([e.address, e.provider, e.region, e.planType, e.notes])) {
      out.add(
        _Hit(
          e.address,
          '静态 IP',
          resolvedExpiry(
            expiryDate: e.expiryDate,
            openedOn: e.openedOn,
            billingCycle: e.billingCycle,
          ),
          '/ips/${e.id}',
        ),
      );
    }
  }
  for (final e in data.cards) {
    if (hit([e.nickname, e.lastFour, e.brand, e.notes])) {
      out.add(
        _Hit('${e.nickname}（尾号 ${e.lastFour}）', '信用卡', null, '/cards/${e.id}'),
      );
    }
  }
  for (final e in data.subscriptions) {
    if (hit([e.name, e.account, e.notes])) {
      out.add(
        _Hit(
          e.name,
          '订阅',
          resolvedExpiry(
            expiryDate: e.expiryDate,
            billingCycle: e.billingCycle,
          ),
          '/subscriptions/${e.id}',
        ),
      );
    }
  }
  return out;
}
