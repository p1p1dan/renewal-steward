import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/dates.dart';
import '../../providers.dart';
import '../widgets/empty_state.dart';
import '../widgets/placeholders.dart';
import '../widgets/resource_card.dart';

class JoinedSeatListPage extends ConsumerWidget {
  const JoinedSeatListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(snapshotProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('我加入的席位'),
        actions: [
          TextButton(onPressed: () => context.push('/joined/new'), child: const Text('添加')),
        ],
      ),
      body: async.when(
        loading: () => const ListPlaceholder(),
        error: (e, _) => Center(child: Text('加载失败：$e')),
        data: (data) {
          final list = [...data.joinedSeats]..sort((a, b) {
            final da = resolvedExpiry(expiryDate: a.expiryDate, openedOn: a.openedOn, billingCycle: a.billingCycle) ?? DateTime(9999);
            final db = resolvedExpiry(expiryDate: b.expiryDate, openedOn: b.openedOn, billingCycle: b.billingCycle) ?? DateTime(9999);
            return da.compareTo(db);
          });
          if (list.isEmpty) {
            return EmptyState(
              icon: Icons.person_outline,
              title: '还没有加入的席位',
              message: '这里记的是：你只是成员，管理员账户不在本应用里管理。费用与收入请手记或确认后再入账。',
              actionLabel: '添加我加入的席位',
              onAction: () => context.push('/joined/new'),
            );
          }
          return AdaptiveResourceCollection(
            items: [
              for (final e in list)
                ResourceCardData(
                  title: e.account,
                  subtitle: e.workspaceName.trim().isEmpty ? '加入的席位' : '加入的席位  ${e.workspaceName.trim()}',
                  expiry: resolvedExpiry(
                    expiryDate: e.expiryDate,
                    openedOn: e.openedOn,
                    billingCycle: e.billingCycle,
                  ),
                  onTap: () => context.push('/joined/${e.id}'),
                ),
            ],
          );
        },
      ),
    );
  }
}
