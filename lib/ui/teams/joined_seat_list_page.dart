import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/dates.dart';
import '../../core/enums.dart';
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
          final list = [...data.joinedSeats]..sort((a, b) {
            final da = resolvedExpiry(expiryDate: a.expiryDate, openedOn: a.openedOn, billingCycle: a.billingCycle) ?? DateTime(9999);
            final db = resolvedExpiry(expiryDate: b.expiryDate, openedOn: b.openedOn, billingCycle: b.billingCycle) ?? DateTime(9999);
            return da.compareTo(db);
          });
          if (list.isEmpty) {
            return EmptyState(
              icon: Icons.person_outline,
              title: '还没有登记子号',
              message: '如果你以成员身份加入了别人管理的团队，可以在这里添加。你自己管理的团队成员，请在「我的团队」里查看。',
              actionLabel: '添加子号',
              onAction: () => context.push('/joined/new'),
            );
          }
          return AdaptiveResourceCollection(
            items: [
              for (final e in list)
                ResourceCardData(
                  title: e.account,
                  subtitle: e.workspaceName.trim().isEmpty
                      ? '成员'
                      : '成员 · ${e.workspaceName.trim()}',
                  expiry: resolvedExpiry(
                    expiryDate: e.expiryDate,
                    openedOn: e.openedOn,
                    billingCycle: e.billingCycle,
                  ),
                  fee: e.fee,
                  currency: e.fee == null ? null : MoneyCurrency.fromCode(e.currency),
                  display: settings.displayCurrency,
                  fx: settings.fxTable,
                  onTap: () => context.push('/joined/${e.id}'),
                ),
            ],
          );
        },
      ),
    );
  }
}
