
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/dates.dart';
import '../../core/enums.dart';
import '../../providers.dart';
import '../widgets/empty_state.dart';
import '../widgets/resource_tile.dart';

class ServerListPage extends ConsumerStatefulWidget {
  const ServerListPage({super.key});
  @override
  ConsumerState<ServerListPage> createState() => _ServerListPageState();
}

class _ServerListPageState extends ConsumerState<ServerListPage> {
  final _search = TextEditingController();
  var _query = '';
  @override
  void dispose() { _search.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(snapshotProvider).asData?.value;
    var list = [...(data?.servers ?? const [])];
    final q = _query.trim().toLowerCase();
    if (q.isNotEmpty) {
      list = list.where((e) => [e.name, e.provider, e.primaryIp, e.region, e.specs, e.notes].any((s) => s.toLowerCase().contains(q))).toList();
    }
    list.sort((a, b) {
      final da = parseIsoDate(a.expiryDate) ?? DateTime(9999);
      final db = parseIsoDate(b.expiryDate) ?? DateTime(9999);
      return da.compareTo(db);
    });
    return Scaffold(
      appBar: AppBar(title: const Text('服务器')),
      floatingActionButton: FloatingActionButton(onPressed: () => context.push('/servers/new'), child: const Icon(Icons.add)),
      body: Column(children: [
        Padding(padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: SearchBox(controller: _search, hint: '搜索名称、供应商或 IP', onChanged: (v) => setState(() => _query = v))),
        Expanded(child: data == null
          ? const Center(child: CircularProgressIndicator())
          : list.isEmpty
          ? EmptyState(icon: Icons.dns_outlined, title: '还没有服务器', message: '把各家 VPS 收拢到一起，续费日不同也不怕漏。服务器详情里还可以登记部署的应用。', actionLabel: '添加服务器', onAction: () => context.push('/servers/new'))
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 88),
              itemCount: list.length,
              itemBuilder: (context, i) {
                final e = list[i];
                final n = data.appsForServer(e.id).length;
                return ResourceTile(
                  title: e.name,
                  subtitle: [e.provider, e.region, e.primaryIp, if (n > 0) '$n 个应用'].where((s) => s.isNotEmpty).join(' · '),
                  expiry: parseIsoDate(e.expiryDate),
                  fee: e.fee,
                  currency: MoneyCurrency.fromCode(e.currency),
                  onTap: () => context.push('/servers/${e.id}'),
                );
              },
            )),
      ]),
    );
  }
}
