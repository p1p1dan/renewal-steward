
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/card_mask.dart';
import '../../core/dates.dart';
import '../../core/enums.dart';
import '../../providers.dart';
import '../../core/seats.dart';
import '../forms/common_fields.dart';
import '../forms/seat_emails_field.dart';
import '../widgets/confirm.dart';

class TeamEditPage extends ConsumerStatefulWidget {
  const TeamEditPage({super.key, this.id});
  final int? id;
  @override
  ConsumerState<TeamEditPage> createState() => _TeamEditPageState();
}

class _TeamEditPageState extends ConsumerState<TeamEditPage> {
  final _form = GlobalKey<FormState>();
  final _account = TextEditingController();
  final _seats = TextEditingController(text: '1');
  final _workspace = TextEditingController();
  final _premium = TextEditingController(text: '1');
  final _standard = TextEditingController(text: '0');
  List<String> _emails = [];
  int _seatCount = 1;
  final _override = TextEditingController();
  final _fee = TextEditingController();
  final _notes = TextEditingController();
  DateTime? _opened;
  DateTime? _expiry;
  MoneyCurrency _currency = MoneyCurrency.usd;
  BillingCycle _cycle = BillingCycle.monthly;
  TeamStatus _status = TeamStatus.active;
  int? _cardId;
  int? _domainId;
  int? _ipId;
  var _ready = false;
  bool get _isNew => widget.id == null;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.id != null) {
        final e = ref.read(snapshotProvider).asData?.value.teamById(widget.id!);
        if (e != null) {
          _account.text = e.account;
          _seatCount = clampSeatCount(e.seatCount);
          _seats.text = '$_seatCount';
          _workspace.text = e.workspaceName;
          final premium = premiumSeatTotal(
            seatCount: e.seatCount,
            premiumSeatCount: e.premiumSeatCount,
            standardSeatCount: e.standardSeatCount,
          );
          _premium.text = '$premium';
          _standard.text = '${e.standardSeatCount}';
          _emails = decodeSeatEmails(e.seatEmails);
          _override.text = groupCardNumber(e.cardNumberOverride);
          _fee.text = e.fee?.toString() ?? '';
          _notes.text = e.notes;
          _opened = parseIsoDate(e.openedOn);
          _expiry = parseIsoDate(e.expiryDate);
          _currency = MoneyCurrency.fromCode(e.currency);
          _cycle = BillingCycle.fromName(e.billingCycle);
          _status = TeamStatus.fromName(e.status);
          _cardId = e.creditCardId;
          _domainId = e.domainId;
          _ipId = e.staticIpId;
        }
      }
      setState(() => _ready = true);
    });
  }

  @override
  void dispose() {
    _account.dispose(); _seats.dispose(); _workspace.dispose(); _premium.dispose(); _standard.dispose(); _override.dispose(); _fee.dispose(); _notes.dispose();
    super.dispose();
  }

  Future<void> _onSeatCountChanged(String raw) async {
    final parsed = int.tryParse(raw.trim());
    if (parsed == null) return;
    final next = clampSeatCount(parsed);
    if (next == _seatCount) return;
    if (reducingWouldDropEmails(next, _emails)) {
      final dropped = droppedFilledCount(next, _emails);
      final ok = await confirmAction(
        context,
        title: '减少席位？',
        message: '减少到 $next 席会去掉后面 $dropped 个已填邮箱。确定要继续吗？',
      );
      if (!ok) {
        _seats.text = '$_seatCount';
        _seats.selection = TextSelection.collapsed(offset: _seats.text.length);
        return;
      }
    }
    setState(() {
      _emails = alignSeatEmailSlots(next, _emails);
      _seatCount = next;
    });
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final repo = ref.read(repositoryProvider);
    final premium = int.tryParse(_premium.text.trim()) ?? 0;
    final standard = int.tryParse(_standard.text.trim()) ?? 0;
    final seats = clampSeatCount(
      (premium + standard) > 0 ? (premium + standard) : (int.tryParse(_seats.text.trim()) ?? _seatCount),
    );
    final fee = optionalAmount(_fee.text);
    final opened = _opened == null ? null : formatIso(_opened!);
    final expiry = _expiry == null ? null : formatIso(_expiry!);
    if (_isNew) {
      await repo.addClaudeTeam(account: _account.text, seatCount: seats, seatEmails: _emails, creditCardId: _cardId, cardNumberOverride: _override.text, openedOn: opened, domainId: _domainId, staticIpId: _ipId, fee: fee, currency: _currency, expiryDate: expiry, billingCycle: _cycle, notes: _notes.text, status: _status, workspaceName: _workspace.text, premiumSeatCount: premium, standardSeatCount: standard, isJoinedSeat: false);
    } else {
      await repo.updateClaudeTeam(id: widget.id!, account: _account.text, seatCount: seats, seatEmails: _emails, creditCardId: _cardId, cardNumberOverride: _override.text, openedOn: opened, domainId: _domainId, staticIpId: _ipId, fee: fee, currency: _currency, expiryDate: expiry, billingCycle: _cycle, notes: _notes.text, status: _status, workspaceName: _workspace.text, premiumSeatCount: premium, standardSeatCount: standard, isJoinedSeat: false);
    }
    if (mounted) { showToast(context, '已保存'); context.pop(); }
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    final snap = ref.watch(snapshotProvider).asData?.value;
    return Scaffold(
      appBar: AppBar(title: Text(_isNew ? '添加管理员账户' : '编辑管理员账户')),
      body: Form(key: _form, child: ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 40), children: [
        const FieldLabel('管理员账户', required: true),
        AppTextField(controller: _account, hint: 'team@example.com', validator: requiredText, keyboardType: TextInputType.emailAddress, autofillHints: const [AutofillHints.email]),
        const FieldLabel('工作区名称（可选）'),
        AppTextField(controller: _workspace, hint: '例如团队或工作区的名称'),
        const FieldLabel('高级席位数'),
        AppTextField(
          controller: _premium,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          onChanged: (_) {
            final p = int.tryParse(_premium.text.trim()) ?? 0;
            final s = int.tryParse(_standard.text.trim()) ?? 0;
            _onSeatCountChanged('${p + s}');
          },
        ),
        const FieldLabel('标准席位数'),
        AppTextField(
          controller: _standard,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          onChanged: (_) {
            final p = int.tryParse(_premium.text.trim()) ?? 0;
            final s = int.tryParse(_standard.text.trim()) ?? 0;
            _onSeatCountChanged('${p + s}');
          },
        ),
        SeatEmailsField(
          key: ValueKey(_seatCount),
          seatCount: _seatCount,
          emails: _emails,
          onChanged: (v) => _emails = v,
          onTruncateNeeded: (dropped) async {
            final ok = await confirmAction(
              context,
              title: '减少席位？',
              message: '减少到 $_seatCount 席会去掉后面 $dropped 个已填邮箱。确定要继续吗？未确认则保持原来的席位数。',
            );
            return ok;
          },
        ),
        const FieldLabel('开通日期'),
        DatePickerField(value: _opened, onChanged: (d) => setState(() => _opened = d)),
        const FieldLabel('订阅到期 / 续费日'),
        DatePickerField(value: _expiry, onChanged: (d) => setState(() => _expiry = d)),
        const FieldLabel('订阅费用'),
        MoneyField(controller: _fee),
        const FieldLabel('币种'),
        CurrencyPicker(value: _currency, onChanged: (v) => setState(() => _currency = v)),
        const FieldLabel('计费周期'),
        CyclePicker(value: _cycle, onChanged: (v) => setState(() => _cycle = v ?? BillingCycle.monthly)),
        const FieldLabel('状态'),
        DropdownButtonFormField<TeamStatus>(
          // ignore: deprecated_member_use
          value: _status,
          items: [for (final s in TeamStatus.values) DropdownMenuItem(value: s, child: Text(s.label))],
          onChanged: (v) => setState(() => _status = v ?? TeamStatus.active),
        ),
        const FieldLabel('充值卡（关联已有卡）'),
        LinkPicker<int>(
          value: _cardId,
          items: [...(snap?.cards.map((c) => c.id) ?? const <int>[])],
          labelOf: (id) { final c = snap!.cardById(id)!; return '${c.nickname}（尾号 ${c.lastFour}）'; },
          onChanged: (v) => setState(() => _cardId = v),
        ),
        const FieldLabel('或另行填写卡号（仅本机，列表掩码）'),
        AppTextField(controller: _override, keyboardType: TextInputType.number, inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9 ]'))]),
        const FieldLabel('对应域名'),
        LinkPicker<int>(
          value: _domainId,
          items: [...(snap?.domains.map((c) => c.id) ?? const <int>[])],
          labelOf: (id) => snap!.domainById(id)!.name,
          onChanged: (v) => setState(() => _domainId = v),
        ),
        const FieldLabel('关联静态 IP'),
        LinkPicker<int>(
          value: _ipId,
          items: [...(snap?.ips.map((c) => c.id) ?? const <int>[])],
          labelOf: (id) => snap!.ipById(id)!.address,
          onChanged: (v) => setState(() => _ipId = v),
        ),
        const FieldLabel('备注'),
        AppTextField(controller: _notes, maxLines: 3),
        const SizedBox(height: 24),
        FilledButton(onPressed: _save, child: const Text('保存')),
        if (_isNew) ...[
          const SizedBox(height: 8),
          TextButton(onPressed: () => context.push('/wizard'), child: const Text('或改用「开通一套」向导')),
        ],
      ])),
    );
  }
}
