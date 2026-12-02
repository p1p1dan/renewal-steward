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
      appBar: AppBar(
        title: const Text('帐盘'),
        actions: addTextAction(context),
      ),
      body: snap.when(
        loading: () => const ListPlaceholder(),
        error: (e, _) => Center(child: Text('加载失败：$e')),
        data: (data) => _body(context, data, settings.displayCurrency, settings.fxTable),
      ),
    );
  }

  Widget _body(BuildContext context, InventorySnapshot data, MoneyCurrency display, FxTable fx) {
    final q = _query.trim().toLowerCase();
    final hits = q.isEmpty ? const <_Hit>[] : _searchAll(data, q);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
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
            for (final h in hits)
              ResourceTile(
                title: h.title,
                subtitle: h.subtitle,
                expiry: h.expiry,
                onTap: () => context.push(h.path),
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
            for (final e in data.managedTeams.take(5))
              ResourceTile(
                title: e.account,
                subtitle: organizationSeatSummary(
                  seatCount: e.seatCount,
                  premiumSeatCount: e.premiumSeatCount,
                  standardSeatCount: e.standardSeatCount,
                ),
                expiry: parseIsoDate(e.expiryDate),
                fee: e.fee,
                currency: MoneyCurrency.fromCode(e.currency),
                display: display,
                fx: fx,
                onTap: () => context.push('/teams/${e.id}'),
              ),
          const SizedBox(height: 8),
          _LinkRow(
            title: '我加入的席位',
            count: data.joinedSeats.length,
            onTap: () => context.push('/joined'),
          ),
          const SizedBox(height: 12),
          _LinkRow(title: '服务器', count: data.servers.length, onTap: () => context.push('/servers')),
          _LinkRow(title: '域名', count: data.domains.length, onTap: () => context.push('/domains')),
          _LinkRow(title: '静态 IP', count: data.ips.length, onTap: () => context.push('/ips')),
          _LinkRow(title: '订阅', count: data.subscriptions.length, onTap: () => context.push('/subscriptions')),
          _LinkRow(title: '信用卡', count: data.cards.length, onTap: () => context.push('/cards')),
        ],
      ],
    );
  }
}

class _LinkRow extends StatelessWidget {
  const _LinkRow({required this.title, required this.count, required this.onTap});

  final String title;
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              Expanded(child: Text(title, style: Theme.of(context).textTheme.bodyLarge)),
              Text(
                '$count',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontFeatures: kTabularFigures),
              ),
              const SizedBox(width: 4),
              Icon(Icons.chevron_right, color: colors.muted),
            ],
          ),
        ),
      ),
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
      out.add(_Hit(e.account, '团队', parseIsoDate(e.expiryDate), '/teams/${e.id}'));
    }
  }
  for (final e in data.joinedSeats) {
    final name = e.workspaceName.trim().isEmpty ? e.account : e.workspaceName;
    if (hit([e.account, e.workspaceName, e.notes])) {
      out.add(_Hit(name, '加入的席位', parseIsoDate(e.expiryDate), '/joined/${e.id}'));
    }
  }
  for (final e in data.domains) {
    if (hit([e.name, e.registrar, e.notes])) {
      out.add(_Hit(e.name, '域名', parseIsoDate(e.expiryDate), '/domains/${e.id}'));
    }
  }
  for (final e in data.servers) {
    if (hit([e.name, e.provider, e.primaryIp, e.region, e.notes])) {
      out.add(_Hit(e.name, '服务器', parseIsoDate(e.expiryDate), '/servers/${e.id}'));
    }
  }
  for (final e in data.ips) {
    if (hit([e.address, e.provider, e.region, e.planType, e.notes])) {
      out.add(_Hit(e.address, '静态 IP', parseIsoDate(e.expiryDate), '/ips/${e.id}'));
    }
  }
  for (final e in data.cards) {
    if (hit([e.nickname, e.lastFour, e.brand, e.notes])) {
      out.add(_Hit('${e.nickname}（尾号 ${e.lastFour}）', '信用卡', null, '/cards/${e.id}'));
    }
  }
  for (final e in data.subscriptions) {
    if (hit([e.name, e.account, e.notes])) {
      out.add(_Hit(e.name, '订阅', parseIsoDate(e.expiryDate), '/subscriptions/${e.id}'));
    }
  }
  return out;
}
