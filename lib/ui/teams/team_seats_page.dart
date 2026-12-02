import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/seats.dart';
import '../../providers.dart';
import '../widgets/empty_state.dart';

class TeamSeatsPage extends ConsumerWidget {
  const TeamSeatsPage({super.key, required this.teamId});
  final int teamId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snap = ref.watch(snapshotProvider).asData?.value;
    final team = snap?.teamById(teamId);
    if (snap == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (team == null) {
      return Scaffold(appBar: AppBar(), body: const Center(child: Text('找不到这个团队')));
    }
    final emails = [
      for (final s in decodeSeatEmails(team.seatEmails))
        if (s.trim().isNotEmpty) s.trim(),
    ];
    return Scaffold(
      appBar: AppBar(
        title: const Text('席位'),
        actions: [
          TextButton(
            onPressed: () => context.push('/seats/new', extra: teamId),
            child: const Text('添加席位邮箱'),
          ),
        ],
      ),
      body: emails.isEmpty
          ? EmptyState(
              icon: Icons.person_outline,
              title: '还没有成员邮箱',
              message: '席位页只列出已确认、并且挂在这个管理员账户下的成员邮箱。不对每个邮箱标注套餐。',
              actionLabel: '添加席位邮箱',
              onAction: () => context.push('/seats/new', extra: teamId),
            )
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              itemCount: emails.length,
              itemBuilder: (context, i) {
                return ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 56),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(emails[i], style: Theme.of(context).textTheme.bodyLarge),
                  ),
                );
              },
            ),
    );
  }
}
