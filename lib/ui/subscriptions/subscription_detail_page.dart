import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/dates.dart';
import '../../core/enums.dart';
import '../../core/money.dart';
import '../../providers.dart';
import '../widgets/confirm.dart';
import '../widgets/detail_kit.dart';
import '../widgets/expiry_badge.dart';
import '../widgets/renew_sheet.dart';

class SubscriptionDetailPage extends ConsumerWidget {
  const SubscriptionDetailPage({super.key, required this.id});
  final int id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snap = ref.watch(snapshotProvider).asData?.value;
    final e = snap?.subscriptionById(id);
    if (snap == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    if (e == null) return const MissingPage();
    final expiry = resolvedExpiry(
      expiryDate: e.expiryDate,
      billingCycle: e.billingCycle,
    );
    final currency = MoneyCurrency.fromCode(e.currency);
    final cycle = BillingCycle.fromName(e.billingCycle);
    final status = TeamStatus.fromName(e.status);
    final card = snap.cardById(e.creditCardId);

    return Scaffold(
      appBar: AppBar(title: Text(e.name), actions: [
        IconButton(tooltip: '编辑', onPressed: () => context.push('/subscriptions/$id/edit'), icon: const Icon(Icons.edit_outlined)),
        IconButton(tooltip: '删除', onPressed: () async {
          final ok = await confirmAction(context, title: '删除这个订阅？', message: '只删除这条订阅记录，不会改已经记过的流水。', confirmLabel: '删除', destructive: true);
          if (!ok || !context.mounted) return;
          await ref.read(repositoryProvider).deleteSubscription(id);
          if (context.mounted) context.pop();
        }, icon: const Icon(Icons.delete_outline)),
      ]),
      body: ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 32), children: [
        ExpiryBadge(expiry: expiry),
        const SizedBox(height: 12),
        DetailCard(children: [
          KvRow('名称', e.name),
          KvRow('账号 / 邮箱', e.account),
          KvRow('状态', status.label),
          KvRow('到期日', e.expiryDate ?? ''),
          KvRow('费用', e.fee == null ? '' : '${formatMoney(e.fee!, currency)} / ${cycle.label}'),
          KvRow(
            '关联信用卡',
            card == null ? '' : '${card.nickname}（尾号 ${card.lastFour}）',
            onTap: card == null ? null : () => context.push('/cards/${card.id}'),
          ),
          KvRow('备注', e.notes),
        ]),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: () => showRenewSheet(context, type: ResourceType.subscription, id: id, title: e.name, currentExpiry: expiry, cycle: cycle, fee: e.fee, currency: currency),
          icon: const Icon(Icons.autorenew),
          label: const Text('记录本次续费'),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () => context.push('/ledger/new', extra: {
            'linkedType': ResourceType.subscription.name,
            'linkedId': id,
            'category': LedgerCategories.renewal,
          }),
          icon: const Icon(Icons.edit_note_outlined),
          label: const Text('记一笔续费开支'),
        ),
      ]),
    );
  }
}
