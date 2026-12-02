import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/card_mask.dart';
import '../../core/enums.dart';
import '../../providers.dart';
import '../widgets/confirm.dart';
import '../widgets/detail_kit.dart';
import '../widgets/masked_secret.dart';
import '../widgets/section_header.dart';

class CardDetailPage extends ConsumerWidget {
  const CardDetailPage({super.key, required this.id});

  final int id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snap = ref.watch(snapshotProvider).asData?.value;
    final card = snap?.cardById(id);
    if (snap == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (card == null) return const MissingPage();

    final brand = CardBrand.fromName(card.brand);
    final domains = snap.domains.where((d) => d.creditCardId == id).toList();
    final teams = snap.teams.where((t) => t.creditCardId == id).toList();
    final exp = (card.expiryMonth != null && card.expiryYear != null)
        ? '${card.expiryMonth.toString().padLeft(2, '0')}/${card.expiryYear}'
        : '未填写（卡面到期仅作备注，不走续费）';

    return Scaffold(
      appBar: AppBar(
        title: Text(card.nickname),
        actions: [
          IconButton(tooltip: '编辑', onPressed: () => context.push('/cards/$id/edit'), icon: const Icon(Icons.edit_outlined)),
          IconButton(
            tooltip: '删除',
            onPressed: () async {
              final ok = await confirmAction(
                context,
                title: '删除这张卡？',
                message: '已绑定的域名和 Claude Team 会解除关联，但不会被删除。',
                confirmLabel: '删除',
                destructive: true,
              );
              if (!ok || !context.mounted) return;
              await ref.read(repositoryProvider).deleteCreditCard(id);
              if (context.mounted) context.pop();
            },
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          DetailCard(
            children: [
              const SectionHeader('卡号'),
              MaskedSecret(
                masked: maskCardNumber(fullNumber: card.fullNumber, lastFour: card.lastFour),
                revealed: card.fullNumber,
              ),
              KvRow('卡组织', brand.label),
              KvRow('昵称', card.nickname),
              KvRow('卡面到期', exp),
              KvRow('备注', card.notes),
            ],
          ),
          const SizedBox(height: 16),
          const SectionHeader('绑定的域名'),
          if (domains.isEmpty)
            const Text('尚未绑定域名')
          else
            for (final d in domains)
              ListTile(
                title: Text(d.name),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/domains/${d.id}'),
              ),
          const SectionHeader('绑定的 Claude Team'),
          if (teams.isEmpty)
            const Text('尚未绑定账号')
          else
            for (final t in teams)
              ListTile(
                title: Text(t.account),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/teams/${t.id}'),
              ),
        ],
      ),
    );
  }
}
