import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/dates.dart';
import '../../core/enums.dart';
import '../../core/money.dart';
import '../../providers.dart';
import '../../theme/app_theme.dart';
import '../widgets/confirm.dart';
import '../widgets/credential_reveal.dart';
import '../widgets/detail_kit.dart';
import '../widgets/remaining_time.dart';
import '../widgets/renew_sheet.dart';

class IpDetailPage extends ConsumerWidget {
  const IpDetailPage({super.key, required this.id});
  final int id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snap = ref.watch(snapshotProvider).asData?.value;
    final settings = ref.watch(settingsProvider);
    final e = snap?.ipById(id);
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
    final currency = MoneyCurrency.fromCode(e.currency);
    final cycle = BillingCycle.fromName(e.billingCycle);
    final server = snap.serverById(e.serverId);
    final domain = snap.domainById(e.domainId);
    final teams = snap.managedTeams.where((t) => t.staticIpId == id).toList();
    final monthly = (e.fee == null || e.fee == 0) ? null : cycle.monthlyEquivalent(e.fee!);
    final monthlyDisplay = monthly == null
        ? null
        : settings.fxTable.convert(monthly, currency, settings.displayCurrency);

    return Scaffold(
      appBar: AppBar(
        title: Text(e.address),
        actions: [
          TextButton(onPressed: () => context.push('/ips/$id/edit'), child: const Text('编辑')),
          TextButton(
            onPressed: () async {
              final ok = await confirmAction(
                context,
                title: '删除这个静态 IP？',
                message: '域名和团队上的绑定会被解除，登录凭证也会一起删除。',
                confirmLabel: '删除',
                destructive: true,
              );
              if (!ok || !context.mounted) return;
              await ref.read(repositoryProvider).deleteStaticIp(id);
              if (context.mounted) context.pop();
            },
            child: const Text('删除'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          RemainingTime(expiry: expiry, large: true),
          const SizedBox(height: 4),
          Text(
            expiry == null ? '未填写到期日' : (inferred ? '按购入周期推算，${formatIso(expiry)}到期' : '${formatIso(expiry)}到期'),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.of(context).muted),
          ),
          const SizedBox(height: 16),
          DetailCard(children: [
            KvRow('类型', e.planType),
            KvRow('地区', e.region),
            KvRow('带宽', e.bandwidth),
            KvRow('端口', e.port?.toString() ?? ''),
            KvRow('协议', e.protocol),
            KvRow('购入', e.openedOn ?? ''),
            KvRow('到期', e.expiryDate ?? ''),
            if (monthlyDisplay != null) ...[
              KvRow('月费', formatMoney(monthlyDisplay, settings.displayCurrency)),
              if (currency != settings.displayCurrency)
                KvRow('月费（原币）', formatMoney(monthly!, currency)),
            ] else
              const KvRow('月费', ''),
            KvRow('关联团队', teams.isEmpty ? '' : teams.map((t) => t.account).join('、'),
                onTap: teams.length == 1 ? () => context.push('/teams/${teams.first.id}') : null),
            KvRow('关联域名', domain?.name ?? '', onTap: domain == null ? null : () => context.push('/domains/${domain.id}')),
            KvRow('绑定服务器', server?.name ?? '', onTap: server == null ? null : () => context.push('/servers/${server.id}')),
            KvRow('备注', e.notes),
          ]),
          const SizedBox(height: 12),
          CredentialReveal(username: e.username, password: e.password),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: () => showRenewSheet(
              context,
              type: ResourceType.staticIp,
              id: id,
              title: e.address,
              currentExpiry: expiry,
              cycle: cycle,
              fee: e.fee,
              currency: currency,
            ),
            child: const Text('记录本次续费'),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: () => context.push('/ledger/new', extra: {
              'linkedType': ResourceType.staticIp.name,
              'linkedId': id,
              'category': LedgerCategories.staticIp,
            }),
            child: const Text('记一笔'),
          ),
        ],
      ),
    );
  }
}
