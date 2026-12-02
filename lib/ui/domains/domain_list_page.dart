import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/dates.dart';
import '../../core/enums.dart';
import '../../core/mailboxes.dart';
import '../../providers.dart';
import '../widgets/empty_state.dart';
import '../widgets/resource_tile.dart';

class DomainListPage extends ConsumerStatefulWidget {
  const DomainListPage({super.key});

  @override
  ConsumerState<DomainListPage> createState() => _DomainListPageState();
}

class _DomainListPageState extends ConsumerState<DomainListPage> {
  final _search = TextEditingController();
  var _query = '';
  var _onlySoon = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(snapshotProvider).asData?.value;
    var list = [...(data?.domains ?? const [])];
    final q = _query.trim().toLowerCase();
    if (q.isNotEmpty) {
      list = list.where((e) {
        final mails = decodeMailboxEmails(e.mailboxEmails);
        final hay = [
          e.name,
          e.registrar,
          e.notes,
          e.mailNotes,
          e.mailInboxUrl ?? '',
          e.registryStatus,
          ...decodeNameservers(e.nameservers),
          for (final m in mails) ...[m.email, m.assignee ?? ''],
        ].join(' ').toLowerCase();
        return hay.contains(q);
      }).toList();
    }
    if (_onlySoon) {
      list = list.where((e) {
        final d = parseIsoDate(e.expiryDate);
        return d != null && daysUntil(d)! <= 60;
      }).toList();
    }
    list.sort((a, b) {
      final da = parseIsoDate(a.expiryDate) ?? DateTime(9999);
      final db = parseIsoDate(b.expiryDate) ?? DateTime(9999);
      return da.compareTo(db);
    });

    return Scaffold(
      appBar: AppBar(title: const Text('域名')),
      floatingActionButton: FloatingActionButton(onPressed: () => context.push('/domains/new'), child: const Icon(Icons.add)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: SearchBox(controller: _search, hint: '搜索域名、注册商或邮箱', onChanged: (v) => setState(() => _query = v)),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: FilterChip(
                label: const Text('60 天内到期'),
                selected: _onlySoon,
                onSelected: (v) => setState(() => _onlySoon = v),
              ),
            ),
          ),
          Expanded(
            child: data == null
                ? const Center(child: CircularProgressIndicator())
                : list.isEmpty
                ? EmptyState(
                    icon: Icons.language_outlined,
                    title: '还没有域名',
                    message: '域名通常和一张信用卡、一个静态 IP 一起用于开通 Claude Team。也可以先单独记下来。',
                    actionLabel: '添加域名',
                    onAction: () => context.push('/domains/new'),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 88),
                    itemCount: list.length,
                    itemBuilder: (context, i) {
                      final e = list[i];
                      final known = decodeMailboxEmails(e.mailboxEmails).length;
                      final bits = [
                        if (e.registrar.isNotEmpty) e.registrar else '域名',
                        if (known > 0) '已知 $known 个邮箱',
                      ];
                      return ResourceTile(
                        title: e.name,
                        subtitle: bits.join(' · '),
                        expiry: parseIsoDate(e.expiryDate),
                        fee: e.fee,
                        currency: MoneyCurrency.fromCode(e.currency),
                        onTap: () => context.push('/domains/${e.id}'),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
