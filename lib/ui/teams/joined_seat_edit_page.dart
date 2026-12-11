import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/dates.dart';
import '../../core/enums.dart';
import '../../core/seats.dart';
import '../../providers.dart';
import '../forms/common_fields.dart';
import '../widgets/confirm.dart';

class JoinedSeatEditPage extends ConsumerStatefulWidget {
  const JoinedSeatEditPage({super.key, this.id});
  final int? id;

  @override
  ConsumerState<JoinedSeatEditPage> createState() => _JoinedSeatEditPageState();
}

class _JoinedSeatEditPageState extends ConsumerState<JoinedSeatEditPage> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _workspace = TextEditingController();
  final _notes = TextEditingController();
  DateTime? _expiry;
  DateTime? _invited;
  var _ready = false;
  String? _emailError;
  bool get _isNew => widget.id == null;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.id != null) {
        final e = ref.read(snapshotProvider).asData?.value.teamById(widget.id!);
        if (e != null) {
          _email.text = e.account;
          _workspace.text = e.workspaceName;
          _notes.text = e.notes;
          _expiry = parseIsoDate(e.expiryDate);
          _invited = parseIsoDate(e.invitedAt);
        }
      }
      setState(() => _ready = true);
    });
  }

  @override
  void dispose() {
    _email.dispose();
    _workspace.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final email = _email.text.trim();
    if (email.isEmpty) {
      setState(() => _emailError = '请填写成员邮箱');
      return;
    }
    final repo = ref.read(repositoryProvider);
    final expiry = _expiry == null ? null : formatIso(_expiry!);
    final invited = _invited == null ? null : formatIso(_invited!);
    if (_isNew) {
      await repo.addClaudeTeam(
        account: email,
        seatCount: 1,
        seatEmails: [email],
        workspaceName: _workspace.text,
        notes: _notes.text,
        expiryDate: expiry,
        invitedAt: invited,
        isJoinedSeat: true,
        premiumSeatCount: 0,
        standardSeatCount: 0,
      );
      await repo.setMemberInvitedAt(email: email, invitedAt: invited);
    } else {
      final existing = ref.read(snapshotProvider).asData?.value.teamById(widget.id!);
      if (existing == null) return;
      await repo.updateClaudeTeam(
        id: widget.id!,
        account: email,
        seatCount: clampSeatCount(existing.seatCount),
        seatEmails: [email],
        creditCardId: existing.creditCardId,
        cardNumberOverride: existing.cardNumberOverride,
        openedOn: existing.openedOn,
        domainId: existing.domainId,
        staticIpId: existing.staticIpId,
        fee: existing.fee,
        currency: MoneyCurrency.fromCode(existing.currency),
        expiryDate: expiry,
        billingCycle: BillingCycle.fromName(existing.billingCycle),
        notes: _notes.text,
        status: TeamStatus.fromName(existing.status),
        isJoinedSeat: true,
        workspaceName: _workspace.text,
        premiumSeatCount: existing.premiumSeatCount,
        standardSeatCount: existing.standardSeatCount,
        updateInvitedAt: true,
        invitedAt: invited,
      );
      await repo.setMemberInvitedAt(email: email, invitedAt: invited);
    }
    if (mounted) {
      showToast(context, '已保存');
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    return Scaffold(
      appBar: AppBar(title: Text(_isNew ? '添加子号' : '编辑子号')),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
          children: [
            const FieldLabel('成员邮箱', required: true),
            AppTextField(
              controller: _email,
              hint: '你的成员邮箱',
              keyboardType: TextInputType.emailAddress,
              validator: requiredText,
              onChanged: (_) {
                if (_emailError != null) setState(() => _emailError = null);
              },
            ),
            if (_emailError != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(_emailError!, style: TextStyle(color: Theme.of(context).colorScheme.error, fontSize: 14)),
              ),
            const FieldLabel('工作区名称'),
            AppTextField(controller: _workspace, hint: '能确定的工作区或团队名称'),
            const FieldLabel('邀请时间'),
            DatePickerField(
              value: _invited,
              hint: '被邀请的日期',
              onChanged: (d) => setState(() => _invited = d),
            ),
            const FieldLabel('到期日（可选）'),
            DatePickerField(value: _expiry, onChanged: (d) => setState(() => _expiry = d)),
            Text(
              '到期日只在你亲手填写时显示。管理员不在本应用里时，不会按 30 天编造到期日。',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const FieldLabel('备注'),
            AppTextField(controller: _notes, maxLines: 3),
            const SizedBox(height: 12),
            Text(
              '没有收据时，请手记或确认后再入账，不会按费用自动生成预估。',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 24),
            FilledButton(onPressed: _save, child: const Text('保存')),
          ],
        ),
      ),
    );
  }
}
