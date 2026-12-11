import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/card_mask.dart';
import '../../core/dates.dart';
import '../../core/enums.dart';
import '../../core/members.dart';
import '../../core/money.dart';
import '../../core/seats.dart';
import '../../providers.dart';
import '../../theme/app_theme.dart';
import '../widgets/confirm.dart';
import '../widgets/detail_kit.dart';
import '../widgets/remaining_time.dart';
import '../widgets/renew_sheet.dart';
import 'joined_seat_detail_page.dart';

class TeamDetailPage extends ConsumerWidget {
  const TeamDetailPage({super.key, required this.id});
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
    if (e.isJoinedSeat) return JoinedSeatDetailPage(id: id);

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
    final card = snap.cardById(e.creditCardId);
    final domain = snap.domainById(e.domainId);
    final ip = snap.ipById(e.staticIpId);
    final overrideFour = lastFourOf(e.cardNumberOverride);
    final cardLabel = card != null
        ? '${card.nickname}（尾号 ${card.lastFour}）'
        : (overrideFour.isEmpty ? '' : '尾号 $overrideFour');
    final premium = premiumSeatTotal(
      seatCount: e.seatCount,
      premiumSeatCount: e.premiumSeatCount,
      standardSeatCount: e.standardSeatCount,
    );
    final standard = e.standardSeatCount;
    final total = organizationSeatTotal(
      seatCount: e.seatCount,
      premiumSeatCount: e.premiumSeatCount,
      standardSeatCount: e.standardSeatCount,
    );
    final emails = [
      for (final s in decodeSeatEmails(e.seatEmails))
        if (s.trim().isNotEmpty) s.trim(),
    ];
    final monthly = (e.fee == null || e.fee == 0) ? null : cycle.monthlyEquivalent(e.fee!);
    final monthlyDisplay = monthly == null
        ? null
        : settings.fxTable.convert(monthly, currency, settings.displayCurrency);

    return Scaffold(
      appBar: AppBar(
        title: Text(e.workspaceName.trim().isEmpty ? e.account : e.workspaceName),
        actions: [
          TextButton(onPressed: () => context.push('/teams/$id/edit'), child: const Text('编辑')),
          TextButton(
            onPressed: () async {
              final ok = await confirmAction(
                context,
                title: '删除这个团队？',
                message: '删除后，其下席位记录也会一起移走。域名、静态 IP 和信用卡不会被删除。',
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
          RemainingTime(expiry: expiry, large: true),
          const SizedBox(height: 4),
          Text(
            expiry == null ? '未填写到期日' : (inferred ? '按购入周期推算，${formatIso(expiry)}到期' : '${formatIso(expiry)}到期'),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.of(context).muted,
            ),
          ),
          const SizedBox(height: 16),
          Text('团队', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          DetailCard(children: [
            KvRow('管理员', e.account),
            KvRow('席位', '${emails.length}/$total'),
            KvRow('高级席位', '$premium'),
            KvRow('标准席位', '$standard'),
            if (monthlyDisplay != null) ...[
              KvRow('月费', formatMoney(monthlyDisplay, settings.displayCurrency)),
              if (currency != settings.displayCurrency)
                KvRow('月费（原币）', formatMoney(monthly!, currency)),
            ] else if (e.fee != null)
              KvRow('费用', formatMoney(e.fee!, currency))
            else
              const KvRow('费用', ''),
          ]),
          const SizedBox(height: 16),
          Text('关联', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          DetailCard(children: [
            KvRow('域名', domain?.name ?? '', onTap: domain == null ? null : () => context.push('/domains/${domain.id}')),
            KvRow('静态 IP', ip?.address ?? '', onTap: ip == null ? null : () => context.push('/ips/${ip.id}')),
            KvRow('信用卡', cardLabel, onTap: card == null ? null : () => context.push('/cards/${card.id}')),
          ]),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Text('团队成员', style: Theme.of(context).textTheme.titleMedium),
              ),
              TextButton(
                onPressed: () => context.push('/seats/new', extra: id),
                child: const Text('添加邮箱'),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            emails.isEmpty
                ? '还没有登记成员邮箱。填在这里的成员会同时出现在「我的子号」。'
                : '这里的成员和「我的子号」是同一份席位关系。',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.of(context).muted,
            ),
          ),
          if (emails.isNotEmpty) ...[
            const SizedBox(height: 8),
            DetailCard(
              children: [
                for (var i = 0; i < emails.length; i++)
                  KvRow(
                    '成员 ${i + 1}',
                    emails[i],
                    onTap: memberByEmail(snap.members, emails[i]) == null
                        ? null
                        : () => context.push(memberPath(emails[i])),
                  ),
              ],
            ),
          ],
          if (e.notes.trim().isNotEmpty) ...[
            const SizedBox(height: 16),
            KvRow('备注', e.notes),
          ],
          const SizedBox(height: 20),
          FilledButton(
            onPressed: () => showRenewSheet(
              context,
              type: ResourceType.claudeTeam,
              id: id,
              title: e.account,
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
