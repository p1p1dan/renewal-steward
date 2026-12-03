import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/dates.dart';
import '../../core/enums.dart';
import '../../core/mailboxes.dart';
import '../../core/money.dart';
import '../../providers.dart';
import '../widgets/confirm.dart';
import '../widgets/detail_kit.dart';
import '../widgets/expiry_badge.dart';
import '../widgets/renew_sheet.dart';
import '../widgets/section_header.dart';

class DomainDetailPage extends ConsumerWidget {
  const DomainDetailPage({super.key, required this.id});
  final int id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snap = ref.watch(snapshotProvider).asData?.value;
    final e = snap?.domainById(id);
    if (snap == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    if (e == null) return const MissingPage();
    final expiry = resolvedExpiry(
      expiryDate: e.expiryDate,
      openedOn: e.openedOn,
      billingCycle: e.billingCycle,
    );
    final card = snap.cardById(e.creditCardId);
    final ip = snap.ipById(e.staticIpId);
    final teams = snap.teams.where((t) => t.domainId == id).toList();
    final currency = MoneyCurrency.fromCode(e.currency);
    final cycle = BillingCycle.fromName(e.billingCycle);
    final nameservers = decodeNameservers(e.nameservers);
    final mailboxes = decodeMailboxEmails(e.mailboxEmails);
    final ipLabel = ip == null ? '' : (ip.port == null ? ip.address : '${ip.address}:${ip.port}');

    return Scaffold(
      appBar: AppBar(
        title: Text(e.name),
        actions: [
          IconButton(tooltip: '编辑', onPressed: () => context.push('/domains/$id/edit'), icon: const Icon(Icons.edit_outlined)),
          IconButton(
            tooltip: '删除',
            onPressed: () async {
              final ok = await confirmAction(context, title: '删除这个域名？', message: '关联的 Claude Team 会解除绑定，但账号本身不会被删除。', confirmLabel: '删除', destructive: true);
              if (!ok || !context.mounted) return;
              await ref.read(repositoryProvider).deleteDomain(id);
              if (context.mounted) context.pop();
            },
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          ExpiryBadge(expiry: expiry),
          const SizedBox(height: 12),
          DetailCard(children: [
            KvRow('域名', e.name),
            KvRow('注册商', e.registrar),
            KvRow('开通日期', e.openedOn ?? ''),
            KvRow('到期日', e.expiryDate ?? ''),
            KvRow('费用', e.fee == null ? '' : '${formatMoney(e.fee!, currency)} / ${cycle.label}'),
            KvRow('绑定信用卡', card == null ? '' : '${card.nickname}（尾号 ${card.lastFour}）', onTap: card == null ? null : () => context.push('/cards/${card.id}')),
            KvRow('绑定静态 IP', ipLabel, onTap: ip == null ? null : () => context.push('/ips/${ip.id}')),
            KvRow('名称服务器', nameservers.isEmpty ? '' : nameservers.join('\n')),
            KvRow('注册状态', e.registryStatus),
            KvRow('收信入口', e.mailInboxUrl ?? ''),
            KvRow('收信说明', e.mailNotes),
            KvRow('备注', e.notes),
          ]),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: () => showRenewSheet(context, type: ResourceType.domain, id: id, title: e.name, currentExpiry: expiry, cycle: cycle, fee: e.fee, currency: currency),
            icon: const Icon(Icons.autorenew),
            label: const Text('记录本次续费'),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => context.push('/ledger/new', extra: {'linkedType': ResourceType.domain.name, 'linkedId': id, 'category': LedgerCategories.renewal}),
            icon: const Icon(Icons.edit_note_outlined),
            label: const Text('记一笔续费开支'),
          ),
          const SectionHeader('已知邮箱'),
          Text(
            mailboxes.isEmpty
                ? '尚未登记已知邮箱。若该域是 catch-all，这里不会自动列出全部地址。'
                : '下列为已知邮箱，不是完整清单。',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          if (mailboxes.isNotEmpty)
            for (final m in mailboxes)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(m.email),
                subtitle: Text([
                  if (m.assignee != null && m.assignee!.isNotEmpty) '分配给 ${m.assignee}',
                  if (m.readonly) '只读',
                  if (m.notes.isNotEmpty) m.notes,
                ].join(' · ')),
              ),
          const SectionHeader('使用该域名的 Claude Team'),
          if (teams.isEmpty)
            const Text('还没有关联账号')
          else
            for (final t in teams)
              ListTile(title: Text(t.account), trailing: const Icon(Icons.chevron_right), onTap: () => context.push('/teams/${t.id}')),
        ],
      ),
    );
  }
}
