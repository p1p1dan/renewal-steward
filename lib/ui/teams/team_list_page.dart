import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/dates.dart';
import '../../core/enums.dart';
import '../../core/seats.dart';
import '../../providers.dart';
import '../widgets/empty_state.dart';
import '../widgets/placeholders.dart';
import '../widgets/resource_card.dart';
import '../widgets/resource_tile.dart';

class TeamListPage extends ConsumerStatefulWidget {
  const TeamListPage({super.key});
  @override
  ConsumerState<TeamListPage> createState() => _TeamListPageState();
}

class _TeamListPageState extends ConsumerState<TeamListPage> {
  final _search = TextEditingController();
  var _query = '';
  @override
  void dispose() { _search.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(snapshotProvider);
    final settings = ref.watch(settingsProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('我管理的团队'),
        actions: [
          TextButton(onPressed: () => context.push('/teams/new'), child: const Text('添加管理员账户')),
        ],
      ),
      body: async.when(
        loading: () => const ListPlaceholder(),
        error: (e, _) => Center(child: Text('加载失败：$e')),
        data: (data) {
          var list = [...data.managedTeams];
          final q = _query.trim().toLowerCase();
          if (q.isNotEmpty) {
            list = list.where((e) {
              final domain = data.domainById(e.domainId)?.name ?? '';
              return [e.account, e.workspaceName, e.notes, domain].any((s) => s.toLowerCase().contains(q));
            }).toList();
          }
          list.sort((a, b) {
            final da = resolvedExpiry(expiryDate: a.expiryDate, openedOn: a.openedOn, billingCycle: a.billingCycle) ?? DateTime(9999);
            final db = resolvedExpiry(expiryDate: b.expiryDate, openedOn: b.openedOn, billingCycle: b.billingCycle) ?? DateTime(9999);
            return da.compareTo(db);
          });
          if (list.isEmpty && q.isEmpty) {
            return EmptyState(
              icon: Icons.groups_outlined,
              title: '还没有管理员账户。有收据的账户可以在这里添加',
              message: '只有收到过类似收据的账户，才记为你管理的管理员账户。',
              actionLabel: '添加管理员账户',
              onAction: () => context.push('/teams/new'),
            );
          }
          return Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
              child: SearchBox(controller: _search, hint: '搜索管理员账户或工作区', onChanged: (v) => setState(() => _query = v)),
            ),
            Expanded(
              child: list.isEmpty
                  ? const Center(child: Text('没有匹配的记录。'))
                  : AdaptiveResourceCollection(
                      items: [
                        for (final e in list)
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
                            display: settings.displayCurrency,
                            fx: settings.fxTable,
                            onTap: () => context.push('/teams/${e.id}'),
                          ),
                      ],
                    ),
            ),
          ]);
        },
      ),
    );
  }
}
