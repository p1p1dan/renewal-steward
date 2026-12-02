import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/dates.dart';
import '../../core/enums.dart';
import '../../core/subscriptions.dart';
import '../../providers.dart';
import '../forms/common_fields.dart';
import '../widgets/confirm.dart';

class SubscriptionEditPage extends ConsumerStatefulWidget {
  const SubscriptionEditPage({super.key, this.id});
  final int? id;

  @override
  ConsumerState<SubscriptionEditPage> createState() => _SubscriptionEditPageState();
}

class _SubscriptionEditPageState extends ConsumerState<SubscriptionEditPage> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _account = TextEditingController();
  final _fee = TextEditingController();
  final _notes = TextEditingController();
  DateTime? _expiry;
  MoneyCurrency _currency = MoneyCurrency.usd;
  BillingCycle _cycle = BillingCycle.monthly;
  TeamStatus _status = TeamStatus.active;
  int? _creditCardId;
  var _ready = false;

  bool get _isNew => widget.id == null;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.id != null) {
        final e = ref.read(snapshotProvider).asData?.value.subscriptionById(widget.id!);
        if (e != null) {
          _name.text = e.name;
          _account.text = e.account;
          _fee.text = e.fee?.toString() ?? '';
          _notes.text = e.notes;
          _expiry = parseIsoDate(e.expiryDate);
          _currency = MoneyCurrency.fromCode(e.currency);
          _cycle = BillingCycle.fromName(e.billingCycle);
          _status = TeamStatus.fromName(e.status);
          _creditCardId = e.creditCardId;
        }
      }
      setState(() => _ready = true);
    });
  }

  @override
  void dispose() {
    _name.dispose();
    _account.dispose();
    _fee.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final repo = ref.read(repositoryProvider);
    final fee = optionalAmount(_fee.text);
    final expiry = _expiry == null ? null : formatIso(_expiry!);
    if (_isNew) {
      await repo.addSubscription(
        name: _name.text,
        account: _account.text,
        creditCardId: _creditCardId,
        fee: fee,
        currency: _currency,
        billingCycle: _cycle,
        expiryDate: expiry,
        notes: _notes.text,
        status: _status,
      );
    } else {
      await repo.updateSubscription(
        id: widget.id!,
        name: _name.text,
        account: _account.text,
        creditCardId: _creditCardId,
        fee: fee,
        currency: _currency,
        billingCycle: _cycle,
        expiryDate: expiry,
        notes: _notes.text,
        status: _status,
      );
    }
    if (mounted) {
      showToast(context, '已保存');
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    final snap = ref.watch(snapshotProvider).asData?.value;
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(_isNew ? '添加订阅' : '编辑订阅')),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
          children: [
            const FieldLabel('名称', required: true),
            AppTextField(
              controller: _name,
              hint: '例如 ChatGPT Plus、Grok，也可自己写',
              validator: requiredText,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 8),
            Text('常见服务（点一下填入，仍可再改）', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final name in (suggestSubscriptionNames(_name.text).isEmpty
                        ? presetSubscriptionNames
                        : suggestSubscriptionNames(_name.text))
                    .take(12))
                  ActionChip(
                    label: Text(name),
                    onPressed: () {
                      _name.text = name;
                      setState(() {});
                    },
                  ),
              ],
            ),
            const FieldLabel('账号 / 邮箱'),
            AppTextField(controller: _account, hint: '可选', keyboardType: TextInputType.emailAddress),
            const FieldLabel('到期日'),
            DatePickerField(value: _expiry, onChanged: (d) => setState(() => _expiry = d)),
            const FieldLabel('费用'),
            MoneyField(controller: _fee),
            const FieldLabel('币种'),
            CurrencyPicker(value: _currency, onChanged: (v) => setState(() => _currency = v)),
            const FieldLabel('计费周期'),
            CyclePicker(value: _cycle, onChanged: (v) => setState(() => _cycle = v ?? BillingCycle.monthly)),
            const FieldLabel('状态'),
            Wrap(
              spacing: 8,
              children: [
                for (final s in TeamStatus.values)
                  ChoiceChip(
                    label: Text(s.label),
                    selected: _status == s,
                    onSelected: (_) => setState(() => _status = s),
                  ),
              ],
            ),
            const FieldLabel('关联信用卡'),
            LinkPicker<int>(
              value: _creditCardId,
              items: [...(snap?.cards.map((s) => s.id) ?? const <int>[])],
              labelOf: (id) {
                final c = snap!.cardById(id)!;
                return '${c.nickname}（尾号 ${c.lastFour}）';
              },
              onChanged: (v) => setState(() => _creditCardId = v),
            ),
            const FieldLabel('备注'),
            AppTextField(controller: _notes, maxLines: 3),
            const SizedBox(height: 24),
            FilledButton(onPressed: _save, child: const Text('保存')),
          ],
        ),
      ),
    );
  }
}
