import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/dates.dart';
import '../../core/enums.dart';
import '../../core/members.dart';
import '../../core/money.dart';
import '../../data/app_database.dart';
import '../../providers.dart';
import '../../theme/app_theme.dart';
import '../forms/common_fields.dart';
import '../widgets/confirm.dart';
import '../widgets/detail_kit.dart';
import '../widgets/remaining_time.dart';

class JoinedSeatDetailPage extends ConsumerWidget {
  const JoinedSeatDetailPage({super.key, this.id, this.email});

  final int? id;
  final String? email;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snap = ref.watch(snapshotProvider).asData?.value;
    final settings = ref.watch(settingsProvider);
    if (snap == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final fromId = id == null ? null : snap.teamById(id);
    final address = (email ?? '').trim().isNotEmpty
        ? email!.trim()
        : (fromId != null && fromId.isJoinedSeat ? fromId.account : '');
    if (address.isEmpty) return const MissingPage(title: '找不到这个成员');
    final member = memberByEmail(snap.members, address);
    if (member == null) return const MissingPage(title: '找不到这个成员');
    final joined = member.joinedSeatId == null
        ? null
        : snap.teamById(member.joinedSeatId);
    final team = member.teamId == null ? null : snap.teamById(member.teamId);
    final managed = snap.managedTeams;
    final currency = joined == null ? null : MoneyCurrency.fromCode(joined.currency);
    final related = joined == null
        ? const <LedgerEntry>[]
        : snap.ledger
            .where(
              (item) =>
                  item.linkedType == ResourceType.claudeTeam.name &&
                  item.linkedId == joined.id,
            )
            .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(member.email),
        actions: [
          if (joined != null)
            TextButton(
              onPressed: () => context.push('/joined/${joined.id}/edit'),
              child: const Text('编辑'),
            ),
          if (joined != null)
            TextButton(
              onPressed: () async {
                final ok = await confirmAction(
                  context,
                  title: '删除这个子号？',
                  message: '只会删除这条外部成员记录。如果这个邮箱还在某个管理员的席位里，成员卡片会留下来。已记入流水的收支仍会保留。',
                  confirmLabel: '删除',
                  destructive: true,
                );
                if (!ok || !context.mounted) return;
                await ref.read(repositoryProvider).deleteClaudeTeam(joined.id);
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
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.of(context).muted,
            ),
          ),
          const SizedBox(height: 8),
          if (member.expiry != null) ...[
            RemainingTime(expiry: member.expiry, large: true),
            const SizedBox(height: 4),
          ],
          Text(
            memberExpiryText(member),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.of(context).muted,
            ),
          ),
          const SizedBox(height: 16),
          DetailCard(
            children: [
              KvRow('成员邮箱', member.email),
              const KvRow('角色', '成员'),
              KvRow(
                '来源',
                member.sourceLabel,
                onTap: team == null ? null : () => context.push('/teams/${team.id}'),
              ),
              if (member.inviteText != null) KvRow('邀请时间', member.inviteText!),
              if (joined != null &&
                  member.source == MemberSource.managedTeam &&
                  joined.workspaceName.trim().isNotEmpty)
                KvRow('外部团队', joined.workspaceName.trim()),
              for (final teamId in member.ambiguousTeamIds)
                if (snap.teamById(teamId) != null)
                  KvRow(
                    '团队',
                    teamDisplayName(snap.teamById(teamId)!),
                    onTap: () => context.push('/teams/$teamId'),
                  ),
              if (joined?.fee != null && currency != null)
                KvRow(
                  '费用',
                  formatMoney(
                    settings.fxTable.convert(
                      joined!.fee!,
                      currency,
                      settings.displayCurrency,
                    ),
                    settings.displayCurrency,
                  ),
                ),
              if (joined != null && joined.notes.trim().isNotEmpty)
                KvRow('备注', joined.notes),
            ],
          ),
          const SizedBox(height: 16),
          Text('所属团队', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          LinkPicker<int>(
            value: member.teamId,
            items: [for (final item in managed) item.id],
            labelOf: (id) {
              final item = snap.teamById(id);
              return item == null ? '团队' : teamDisplayName(item);
            },
            hint: '未绑定',
            onChanged: (value) {
              ref.read(repositoryProvider).bindMember(
                    email: member.email,
                    teamId: value,
                  );
              showToast(context, '已保存');
            },
          ),
          const SizedBox(height: 8),
          Text(
            '选择一个管理员的团队后，这个成员会出现在该团队的成员列表里，也可以从这里打开那个团队。',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppColors.of(context).muted,
            ),
          ),
          const SizedBox(height: 16),
          const FieldLabel('邀请时间'),
          DatePickerField(
            value: parseIsoDate(member.invitedAt),
            hint: '被邀请的日期',
            onChanged: (date) {
              ref.read(repositoryProvider).setMemberInvitedAt(
                    email: member.email,
                    invitedAt: date == null ? null : formatIso(date),
                  );
            },
          ),
          if (joined != null) ...[
            const SizedBox(height: 16),
            Text('相关流水', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            if (related.isEmpty)
              Text(
                '还没有记录。没有收据时，请手记或确认后再入账，不会自动生成费用预估。',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.of(context).muted,
                ),
              )
            else
              for (final item in related)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(item.notes.trim().isEmpty ? item.category : item.notes),
                  subtitle: Text(
                    '${LedgerType.fromName(item.type).label}  ${item.date}${item.isEstimate ? '  估算' : ''}',
                  ),
                  onTap: () => context.push('/ledger/${item.id}/edit'),
                ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () => context.push('/ledger/new', extra: {
                'linkedType': ResourceType.claudeTeam.name,
                'linkedId': joined.id,
                'category': LedgerCategories.teamSeat,
              }),
              child: const Text('记一笔'),
            ),
          ],
        ],
      ),
    );
  }
}
