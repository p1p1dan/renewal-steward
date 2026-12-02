import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/enums.dart';
import '../../providers.dart';
import '../widgets/empty_state.dart';
import '../widgets/resource_tile.dart';

class CardListPage extends ConsumerStatefulWidget {
  const CardListPage({super.key});

  @override
  ConsumerState<CardListPage> createState() => _CardListPageState();
}

class _CardListPageState extends ConsumerState<CardListPage> {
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
    final data = snap.asData?.value;
    final cards = (data?.cards ?? const []).where((c) {
      final q = _query.trim().toLowerCase();
      if (q.isEmpty) return true;
      return [c.nickname, c.lastFour, c.brand, c.notes].any((s) => s.toLowerCase().contains(q));
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('信用卡')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/cards/new'),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: SearchBox(controller: _search, hint: '搜索昵称或尾号', onChanged: (v) => setState(() => _query = v)),
          ),
          Expanded(
            child: data == null
                ? const Center(child: CircularProgressIndicator())
                : cards.isEmpty
                ? EmptyState(
                    icon: Icons.credit_card_outlined,
                    title: '还没有信用卡',
                    message: '一张卡对应一套 Claude Team 时，建议先在这里给卡起个好记的昵称。完整卡号只保存在本机，列表默认只显示尾号。',
                    actionLabel: '添加信用卡',
                    onAction: () => context.push('/cards/new'),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 88),
                    itemCount: cards.length,
                    itemBuilder: (context, i) {
                      final c = cards[i];
                      final brand = CardBrand.fromName(c.brand).label;
                      final exp = (c.expiryMonth != null && c.expiryYear != null)
                          ? '${c.expiryMonth.toString().padLeft(2, '0')}/${c.expiryYear}'
                          : '未填卡面到期';
                      return ResourceTile(
                        title: c.nickname,
                        subtitle: '$brand · 尾号 ${c.lastFour} · $exp',
                        expiry: null,
                        onTap: () => context.push('/cards/${c.id}'),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
