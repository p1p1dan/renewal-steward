import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/dates.dart';
import '../../core/enums.dart';
import '../../providers.dart';
import '../widgets/empty_state.dart';
import '../widgets/resource_card.dart';
import '../widgets/resource_tile.dart';

class SubscriptionListPage extends ConsumerStatefulWidget {
  const SubscriptionListPage({super.key});

  @override
  ConsumerState<SubscriptionListPage> createState() => _SubscriptionListPageState();
}

class _SubscriptionListPageState extends ConsumerState<SubscriptionListPage> {
  final _search = TextEditingController();
  var _query = '';
  var _hideDisabled = true;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(snapshotProvider).asData?.value;
    var list = [...(data?.subscriptions ?? const [])];
    final q = _query.trim().toLowerCase();
    if (q.isNotEmpty) {
      list = list.where((e) {
        final hay = [e.name, e.account, e.notes].join(' ').toLowerCase();
        return hay.contains(q);
      }).toList();
    }
    if (_hideDisabled) {
      list = list.where((e) => TeamStatus.fromName(e.status) != TeamStatus.disabled).toList();
    }
    list.sort((a, b) {
      final da = resolvedExpiry(expiryDate: a.expiryDate, billingCycle: a.billingCycle) ?? DateTime(9999);
      final db = resolvedExpiry(expiryDate: b.expiryDate, billingCycle: b.billingCycle) ?? DateTime(9999);
      return da.compareTo(db);
    });
    return Scaffold(
      appBar: AppBar(
        title: const Text('订阅'),
        actions: [
          IconButton(
            tooltip: '添加订阅',
            icon: const Icon(Icons.add),
            onPressed: () => context.push('/subscriptions/new'),
          ),
        ],
      ),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: SearchBox(controller: _search, hint: '搜索名称、账号或备注', onChanged: (v) => setState(() => _query = v)),
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: FilterChip(
              label: const Text('隐藏已停用'),
              selected: _hideDisabled,
              onSelected: (v) => setState(() => _hideDisabled = v),
            ),
          ),
        ),
        Expanded(
          child: data == null
              ? const Center(child: CircularProgressIndicator())
              : list.isEmpty
                  ? EmptyState(
                      icon: Icons.subscriptions_outlined,
                      title: '还没有订阅',
                      message: '可以把 ChatGPT、Grok、Cursor 等按月或按年付费的服务记在这里。名称可从常见服务里选，也可以自己填写。',
                      actionLabel: '添加订阅',
                      onAction: () => context.push('/subscriptions/new'),
                    )
                  : AdaptiveResourceCollection(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                      items: [
                        for (final e in list)
                          ResourceCardData(
                            title: e.name,
                            subtitle: [
                              if (e.account.trim().isNotEmpty) e.account,
                              TeamStatus.fromName(e.status).label,
                            ].join(' · '),
                            expiry: resolvedExpiry(expiryDate: e.expiryDate, billingCycle: e.billingCycle),
                            fee: e.fee,
                            currency: MoneyCurrency.fromCode(e.currency),
                            onTap: () => context.push('/subscriptions/${e.id}'),
                          ),
                      ],
                    ),
        ),
      ]),
    );
  }
}
