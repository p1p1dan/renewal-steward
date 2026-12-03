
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
import '../widgets/resource_tile.dart';
import '../widgets/section_header.dart';

class ServerDetailPage extends ConsumerWidget {
  const ServerDetailPage({super.key, required this.id});
  final int id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snap = ref.watch(snapshotProvider).asData?.value;
    final e = snap?.serverById(id);
    if (snap == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    if (e == null) return const MissingPage();
    final expiry = resolvedExpiry(
      expiryDate: e.expiryDate,
      openedOn: e.openedOn,
      billingCycle: e.billingCycle,
    );
    final currency = MoneyCurrency.fromCode(e.currency);
    final cycle = BillingCycle.fromName(e.billingCycle);
    final apps = snap.appsForServer(id);
    final ips = snap.ipsForServer(id);

    return Scaffold(
      appBar: AppBar(title: Text(e.name), actions: [
        IconButton(tooltip: '编辑', onPressed: () => context.push('/servers/$id/edit'), icon: const Icon(Icons.edit_outlined)),
        IconButton(tooltip: '删除', onPressed: () async {
          final ok = await confirmAction(context, title: '删除这台服务器？', message: '部署在上面的应用也会一并删除。静态 IP 只会解除绑定。', confirmLabel: '删除', destructive: true);
          if (!ok || !context.mounted) return;
          await ref.read(repositoryProvider).deleteServer(id);
          if (context.mounted) context.pop();
        }, icon: const Icon(Icons.delete_outline)),
      ]),
      body: ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 32), children: [
        ExpiryBadge(expiry: expiry),
        const SizedBox(height: 12),
        DetailCard(children: [
          KvRow('名称', e.name),
          KvRow('供应商', e.provider),
          KvRow('主 IP', e.primaryIp),
          KvRow('地区', e.region),
          KvRow('配置摘要', e.specs),
          KvRow('面板 / 管理地址', e.panelUrl ?? '', onTap: (e.panelUrl == null || e.panelUrl!.isEmpty) ? null : () => openExternalUrl(context, e.panelUrl)),
          KvRow('开通日期', e.openedOn ?? ''),
          KvRow('到期日', e.expiryDate ?? ''),
          KvRow('费用', e.fee == null ? '' : '${formatMoney(e.fee!, currency)} / ${cycle.label}'),
          KvRow('备注', e.notes),
        ]),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: () => showRenewSheet(context, type: ResourceType.server, id: id, title: e.name, currentExpiry: expiry, cycle: cycle, fee: e.fee, currency: currency),
          icon: const Icon(Icons.autorenew), label: const Text('记录本次续费')),
        const SectionHeader('绑定的静态 IP'),
        if (ips.isEmpty) const Text('无。可在静态 IP 详情里绑定到这台机器。')
        else for (final ip in ips)
          ListTile(title: Text(ip.address), subtitle: Text(ip.provider), trailing: const Icon(Icons.chevron_right), onTap: () => context.push('/ips/${ip.id}')),
        SectionHeader('部署应用', trailing: TextButton.icon(onPressed: () => context.push('/servers/$id/apps/new'), icon: const Icon(Icons.add, size: 18), label: const Text('添加'))),
        if (apps.isEmpty)
          const Text('还没有登记应用。把跑在这台机器上的站点记下来，授权或证书到期也能提醒。')
        else
          for (final a in apps)
            ResourceTile(
              title: a.name,
              subtitle: a.url ?? a.description,
              expiry: parseIsoDate(a.expiryDate),
              fee: a.fee,
              currency: a.currency == null ? null : MoneyCurrency.fromCode(a.currency),
              onTap: () => _appActions(context, ref, a.id, a.name, parseIsoDate(a.expiryDate), a.billingCycle == null ? null : BillingCycle.fromName(a.billingCycle), a.fee, a.currency == null ? null : MoneyCurrency.fromCode(a.currency)),
            ),
      ]),
    );
  }

  Future<void> _appActions(BuildContext context, WidgetRef ref, int appId, String name, DateTime? expiry, BillingCycle? cycle, double? fee, MoneyCurrency? currency) async {
    final action = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(child: Column(mainAxisSize: MainAxisSize.min, children: [
        ListTile(title: Text(name), subtitle: const Text('部署应用')),
        if (cycle != null)
          ListTile(leading: const Icon(Icons.autorenew), title: const Text('记录续费 / 授权到期'), onTap: () => Navigator.pop(ctx, 'renew')),
        ListTile(leading: const Icon(Icons.edit_outlined), title: const Text('编辑'), onTap: () => Navigator.pop(ctx, 'edit')),
        ListTile(leading: Icon(Icons.delete_outline, color: Theme.of(ctx).colorScheme.error), title: const Text('删除'), onTap: () => Navigator.pop(ctx, 'delete')),
      ])),
    );
    if (!context.mounted || action == null) return;
    if (action == 'edit') {
      context.push('/apps/$appId/edit');
      return;
    }
    if (action == 'renew' && cycle != null) {
      await showRenewSheet(context, type: ResourceType.deployedApp, id: appId, title: name, currentExpiry: expiry, cycle: cycle, fee: fee, currency: currency);
      return;
    }
    if (action == 'delete') {
      if (!context.mounted) return;
      final ok = await confirmAction(context, title: '删除这个应用？', message: '只删除登记信息，不会动你服务器上的实际程序。', confirmLabel: '删除', destructive: true);
      if (ok) await ref.read(repositoryProvider).deleteDeployedApp(appId);
    }
  }
}
