import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/dates.dart';
import '../../core/enums.dart';
import '../../core/money.dart';
import '../../providers.dart';
import '../../theme/app_theme.dart';
import '../widgets/confirm.dart';
import '../widgets/detail_kit.dart';
import '../widgets/remaining_time.dart';

class JoinedSeatDetailPage extends ConsumerWidget {
  const JoinedSeatDetailPage({super.key, required this.id});
  final int id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snap = ref.watch(snapshotProvider).asData?.value;
    final settings = ref.watch(settingsProvider);
    final e = snap?.teamById(id);
    if (snap == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (e == null) return const MissingPage();
    final expiry = resolvedExpiry(
      expiryDate: e.expiryDate,
      openedOn: e.openedOn,
      billingCycle: e.billingCycle,
    );
    final inferred = expiryWasInferred(
      expiryDate: e.expiryDate,
      openedOn: e.openedOn,
      billingCycle: e.billingCycle,
    );
    final workspace = e.workspaceName.trim();
    final currency = MoneyCurrency.fromCode(e.currency);
    final related = snap.ledger.where((l) => l.linkedType == ResourceType.claudeTeam.name && l.linkedId == id).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(e.account),
        actions: [
          TextButton(onPressed: () => context.push('/joined/$id/edit'), child: const Text('编辑')),
          TextButton(
            onPressed: () async {
              final ok = await confirmAction(
                context,
                title: '删除这个子号？',
                message: '只会删除这条子号记录，已记入流水的收支仍会保留，但不再追溯到该子号。',
                confirmLabel: '删除',
                destructive: true,
              );
              if (!ok || !context.mounted) return;
              await ref.read(repositoryProvider).deleteClaudeTeam(id);
              if (context.mounted) context.pop();
            },
            child: const Text('删除'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Text(
            '我的子号',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.of(context).muted),
          ),
          const SizedBox(height: 8),
          RemainingTime(expiry: expiry, large: true),
          const SizedBox(height: 4),
          Text(
            expiry == null ? '未填写到期日' : (inferred ? '按购入周期推算，${formatIso(expiry)}到期' : '${formatIso(expiry)}到期'),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.of(context).muted),
          ),
          const SizedBox(height: 16),
          DetailCard(children: [
            KvRow('成员邮箱', e.account),
            KvRow('角色', '成员'),
            KvRow('加入的团队', workspace),
            if (e.fee != null)
              KvRow(
                '费用',
                formatMoney(
                  settings.fxTable.convert(e.fee!, currency, settings.displayCurrency),
                  settings.displayCurrency,
                ),
              ),
            KvRow('备注', e.notes),
          ]),
          const SizedBox(height: 16),
          Text('相关流水', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          if (related.isEmpty)
            Text(
              '还没有记录。没有收据时，请手记或确认后再入账，不会自动生成费用预估。',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.of(context).muted),
            )
          else
            for (final item in related)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(item.notes.trim().isEmpty ? item.category : item.notes),
                subtitle: Text('${LedgerType.fromName(item.type).label}  ${item.date}${item.isEstimate ? '  估算' : ''}'),
                onTap: () => context.push('/ledger/${item.id}/edit'),
              ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: () => context.push('/ledger/new', extra: {
              'linkedType': ResourceType.claudeTeam.name,
              'linkedId': id,
              'category': LedgerCategories.teamSeat,
            }),
            child: const Text('记一笔'),
          ),
        ],
      ),
    );
  }
}
