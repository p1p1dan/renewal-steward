import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/enums.dart';
import '../../core/members.dart';
import '../../data/repository.dart';
import '../../providers.dart';
import '../widgets/empty_state.dart';
import '../widgets/placeholders.dart';
import '../widgets/resource_card.dart';

class JoinedSeatListPage extends ConsumerWidget {
  const JoinedSeatListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(snapshotProvider);
    final settings = ref.watch(settingsProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('我的子号'),
        actions: [
          TextButton(onPressed: () => context.push('/joined/new'), child: const Text('添加')),
        ],
      ),
      body: async.when(
        loading: () => const ListPlaceholder(),
        error: (e, _) => Center(child: Text('加载失败：$e')),
        data: (data) {
          final list = [...data.members]..sort((a, b) {
            final da = a.expiry ?? DateTime(9999);
            final db = b.expiry ?? DateTime(9999);
            final byDate = da.compareTo(db);
            if (byDate != 0) return byDate;
            return a.email.compareTo(b.email);
          });
          if (list.isEmpty) {
            return EmptyState(
              icon: Icons.person_outline,
              title: '还没有成员',
              message: '团队席位里的成员、以成员身份加入的外部团队，以及还没绑定团队的相关邮箱，都会出现在这里。管理员在「我的团队」。',
              actionLabel: '添加子号',
              onAction: () => context.push('/joined/new'),
            );
          }
          return AdaptiveResourceCollection(
            items: [
              for (final e in list)
                ResourceCardData(
                  title: e.email,
                  subtitle: _subtitle(e),
                  expiry: e.expiry,
                  fee: _externalFee(data, e),
                  currency: _externalFee(data, e) == null
                      ? null
                      : MoneyCurrency.fromCode(data.teamById(e.joinedSeatId)!.currency),
                  display: settings.displayCurrency,
                  fx: settings.fxTable,
                  onTap: () => context.push(memberPath(e.email)),
                ),
            ],
          );
        },
      ),
    );
  }
}

String _subtitle(TeamMember member) {
  final source = '成员 · ${member.sourceLabel}';
  final invited = member.inviteText;
  if (invited == null || invited.isEmpty) return source;
  return '$source · 邀请 $invited';
}

double? _externalFee(InventorySnapshot data, TeamMember member) {
  if (member.source != MemberSource.externalWorkspace || member.joinedSeatId == null) {
    return null;
  }
  return data.teamById(member.joinedSeatId)?.fee;
}
