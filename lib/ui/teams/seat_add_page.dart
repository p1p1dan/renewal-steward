import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/enums.dart';
import '../../core/seats.dart';
import '../../providers.dart';
import '../forms/common_fields.dart';
import '../widgets/confirm.dart';
import '../widgets/empty_state.dart';

class SeatAddPage extends ConsumerStatefulWidget {
  const SeatAddPage({super.key, this.teamId});
  final int? teamId;

  @override
  ConsumerState<SeatAddPage> createState() => _SeatAddPageState();
}

class _SeatAddPageState extends ConsumerState<SeatAddPage> {
  final _email = TextEditingController();
  int? _teamId;
  String? _emailError;

  @override
  void initState() {
    super.initState();
    _teamId = widget.teamId;
  }

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final email = _email.text.trim();
    if (email.isEmpty) {
      setState(() => _emailError = '请填写成员邮箱');
      return;
    }
    if (!email.contains('@')) {
      setState(() => _emailError = '请填写有效的邮箱');
      return;
    }
    if (_teamId == null) {
      showToast(context, '请先选择一个管理员账户');
      return;
    }
    final repo = ref.read(repositoryProvider);
    final snap = ref.read(snapshotProvider).asData?.value;
    final team = snap?.teamById(_teamId!);
    if (team == null || team.isJoinedSeat) {
      showToast(context, '席位邮箱必须挂到一个已有的管理员账户下');
      return;
    }
    final emails = [...decodeSeatEmails(team.seatEmails)];
    final slot = emails.indexWhere((s) => s.trim().isEmpty);
    if (slot >= 0) {
      emails[slot] = email;
    } else {
      emails.add(email);
    }
    final seatCount = emails.length > team.seatCount ? emails.length : team.seatCount;
    await repo.updateClaudeTeam(
      id: team.id,
      account: team.account,
      seatCount: seatCount,
      seatEmails: alignSeatEmailSlots(seatCount, emails),
      creditCardId: team.creditCardId,
      cardNumberOverride: team.cardNumberOverride,
      openedOn: team.openedOn,
      domainId: team.domainId,
      staticIpId: team.staticIpId,
      fee: team.fee,
      currency: MoneyCurrency.fromCode(team.currency),
      expiryDate: team.expiryDate,
      billingCycle: BillingCycle.fromName(team.billingCycle),
      notes: team.notes,
      status: TeamStatus.fromName(team.status),
      workspaceName: team.workspaceName,
      premiumSeatCount: team.premiumSeatCount,
      standardSeatCount: team.standardSeatCount,
      isJoinedSeat: false,
    );
    if (mounted) {
      showToast(context, '已保存');
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final snap = ref.watch(snapshotProvider).asData?.value;
    final teams = snap?.managedTeams ?? const [];
    if (snap != null && teams.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('添加席位邮箱')),
        body: EmptyState(
          icon: Icons.groups_outlined,
          title: '还没有管理员账户。有收据的账户可以在这里添加',
          message: '席位邮箱必须挂到一个已有的管理员账户下，不能另存成一条独立团队。',
          actionLabel: '添加管理员账户',
          onAction: () => context.push('/teams/new'),
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(title: const Text('添加席位邮箱')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
        children: [
          const FieldLabel('挂到管理员账户', required: true),
          LinkPicker<int>(
            value: _teamId,
            items: [for (final t in teams) t.id],
            labelOf: (id) => snap?.teamById(id)?.account ?? '团队 #$id',
            onChanged: (v) => setState(() => _teamId = v),
          ),
          const FieldLabel('成员邮箱', required: true),
          AppTextField(
            controller: _email,
            hint: 'member@example.com',
            keyboardType: TextInputType.emailAddress,
            onChanged: (_) {
              if (_emailError != null) setState(() => _emailError = null);
            },
          ),
          if (_emailError != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                _emailError!,
                style: TextStyle(color: Theme.of(context).colorScheme.error, fontSize: 14),
              ),
            ),
          const SizedBox(height: 24),
          FilledButton(onPressed: _save, child: const Text('保存')),
        ],
      ),
    );
  }
}
