import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/enums.dart';
import '../../data/repository.dart';
import '../../providers.dart';
import '../../theme/app_theme.dart';
import '../widgets/placeholders.dart';
import '../widgets/resource_tile.dart';

class TodosPage extends ConsumerWidget {
  const TodosPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snap = ref.watch(snapshotProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('全部待办')),
      body: snap.when(
        loading: () => const ListPlaceholder(),
        error: (e, _) => Center(child: Text('加载失败：$e')),
        data: (data) {
          final items = collectUpcoming(data, windowDays: 3650);
          if (items.isEmpty) {
            return Center(
              child: Text(
                '最近没有即将到期的项目。',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: AppColors.of(context).muted,
                ),
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            itemCount: items.length,
            itemBuilder: (context, i) {
              final item = items[i];
              return ResourceTile(
                title: item.title,
                subtitle: item.subtitle,
                expiry: item.expiry,
                onTap: () {
                  switch (item.type) {
                    case ResourceType.domain:
                      context.push('/domains/${item.id}');
                    case ResourceType.staticIp:
                      context.push('/ips/${item.id}');
                    case ResourceType.server:
                      context.push('/servers/${item.id}');
                    case ResourceType.claudeTeam:
                      context.push('/teams/${item.id}');
                    case ResourceType.subscription:
                      context.push('/subscriptions/${item.id}');
                    case ResourceType.deployedApp:
                      final app = data.appById(item.id);
                      if (app != null) context.push('/servers/${app.serverId}');
                    case ResourceType.creditCard:
                      context.push('/cards/${item.id}');
                  }
                },
              );
            },
          );
        },
      ),
    );
  }
}
