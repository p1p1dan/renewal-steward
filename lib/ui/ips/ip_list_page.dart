import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/dates.dart';
import '../../core/enums.dart';
import '../../providers.dart';
import '../widgets/empty_state.dart';
import '../widgets/placeholders.dart';
import '../widgets/resource_tile.dart';

class IpListPage extends ConsumerStatefulWidget {
  const IpListPage({super.key});
  @override
  ConsumerState<IpListPage> createState() => _IpListPageState();
}

class _IpListPageState extends ConsumerState<IpListPage> {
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
        title: const Text('静态 IP'),
        actions: [
          TextButton(onPressed: () => context.push('/ips/new'), child: const Text('添加')),
        ],
      ),
      body: async.when(
        loading: () => const ListPlaceholder(),
        error: (e, _) => Center(child: Text('加载失败：$e')),
        data: (data) {
          var list = [...data.ips];
          final q = _query.trim().toLowerCase();
          if (q.isNotEmpty) {
            list = list.where((e) {
              final hay = [e.address, e.region, e.bandwidth, e.planType, e.provider, e.notes].join(' ').toLowerCase();
              return hay.contains(q);
            }).toList();
          }
          list.sort((a, b) {
            final da = parseIsoDate(a.expiryDate) ?? DateTime(9999);
            final db = parseIsoDate(b.expiryDate) ?? DateTime(9999);
            return da.compareTo(db);
          });
          if (list.isEmpty && q.isEmpty) {
            return EmptyState(
              icon: Icons.router_outlined,
              title: '还没有静态 IP',
              message: '列表只显示地址、地区、带宽和到期状态。端口、协议和登录凭证在详情里查看。',
              actionLabel: '添加静态 IP',
              onAction: () => context.push('/ips/new'),
            );
          }
          return Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
              child: SearchBox(controller: _search, hint: '搜索 IP、地区或带宽', onChanged: (v) => setState(() => _query = v)),
            ),
            Expanded(
              child: list.isEmpty
                  ? const Center(child: Text('没有匹配的记录。'))
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                      itemCount: list.length,
                      itemBuilder: (context, i) {
                        final e = list[i];
                        final bits = [
                          if (e.region.trim().isNotEmpty) e.region.trim(),
                          if (e.bandwidth.trim().isNotEmpty) e.bandwidth.trim(),
                        ];
                        return ResourceTile(
                          title: e.address,
                          subtitle: bits.isEmpty ? null : bits.join('  '),
                          expiry: parseIsoDate(e.expiryDate),
                          fee: e.fee,
                          currency: MoneyCurrency.fromCode(e.currency),
                          display: settings.displayCurrency,
                          fx: settings.fxTable,
                          onTap: () => context.push('/ips/${e.id}'),
                        );
                      },
                    ),
            ),
          ]);
        },
      ),
    );
  }
}
