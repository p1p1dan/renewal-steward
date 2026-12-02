import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/dates.dart';
import '../../core/enums.dart';
import '../../core/mailboxes.dart';
import '../../providers.dart';
import '../forms/common_fields.dart';
import '../widgets/confirm.dart';

class DomainEditPage extends ConsumerStatefulWidget {
  const DomainEditPage({super.key, this.id});
  final int? id;

  @override
  ConsumerState<DomainEditPage> createState() => _DomainEditPageState();
}

class _MailboxDraft {
  _MailboxDraft({
    String email = '',
    String assignee = '',
    String notes = '',
    this.readonly = false,
  })  : email = TextEditingController(text: email),
        assignee = TextEditingController(text: assignee),
        notes = TextEditingController(text: notes);

  final TextEditingController email;
  final TextEditingController assignee;
  final TextEditingController notes;
  bool readonly;

  void dispose() {
    email.dispose();
    assignee.dispose();
    notes.dispose();
  }

  DomainMailboxEntry? toEntry() {
    final e = email.text.trim();
    if (e.isEmpty) return null;
    return DomainMailboxEntry(
      email: e,
      assignee: assignee.text.trim().isEmpty ? null : assignee.text.trim(),
      notes: notes.text.trim(),
      readonly: readonly,
    );
  }
}

class _DomainEditPageState extends ConsumerState<DomainEditPage> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _registrar = TextEditingController();
  final _fee = TextEditingController();
  final _nameservers = TextEditingController();
  final _mailInboxUrl = TextEditingController();
  final _mailNotes = TextEditingController();
  final _registryStatus = TextEditingController();
  final _notes = TextEditingController();
  final _mailboxes = <_MailboxDraft>[];
  DateTime? _opened;
  DateTime? _expiry;
  MoneyCurrency _currency = MoneyCurrency.usd;
  BillingCycle _cycle = BillingCycle.yearly;
  int? _cardId;
  int? _ipId;
  var _ready = false;
  bool get _isNew => widget.id == null;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.id != null) {
        final e = ref.read(snapshotProvider).asData?.value.domainById(widget.id!);
        if (e != null) {
          _name.text = e.name;
          _registrar.text = e.registrar;
          _fee.text = e.fee?.toString() ?? '';
          _nameservers.text = decodeNameservers(e.nameservers).join('\n');
          _mailInboxUrl.text = e.mailInboxUrl ?? '';
          _mailNotes.text = e.mailNotes;
          _registryStatus.text = e.registryStatus;
          _notes.text = e.notes;
          _opened = parseIsoDate(e.openedOn);
          _expiry = parseIsoDate(e.expiryDate);
          _currency = MoneyCurrency.fromCode(e.currency);
          _cycle = BillingCycle.fromName(e.billingCycle);
          _cardId = e.creditCardId;
          _ipId = e.staticIpId;
          for (final m in decodeMailboxEmails(e.mailboxEmails)) {
            _mailboxes.add(_MailboxDraft(
              email: m.email,
              assignee: m.assignee ?? '',
              notes: m.notes,
              readonly: m.readonly,
            ));
          }
        }
      }
      setState(() => _ready = true);
    });
  }

  @override
  void dispose() {
    _name.dispose();
    _registrar.dispose();
    _fee.dispose();
    _nameservers.dispose();
    _mailInboxUrl.dispose();
    _mailNotes.dispose();
    _registryStatus.dispose();
    _notes.dispose();
    for (final m in _mailboxes) {
      m.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final repo = ref.read(repositoryProvider);
    final fee = optionalAmount(_fee.text);
    final nameservers = decodeNameservers(_nameservers.text);
    final mailboxes = [
      for (final m in _mailboxes)
        if (m.toEntry() != null) m.toEntry()!,
    ];
    if (_isNew) {
      await repo.addDomain(
        name: _name.text,
        registrar: _registrar.text,
        openedOn: _opened == null ? null : formatIso(_opened!),
        expiryDate: _expiry == null ? null : formatIso(_expiry!),
        fee: fee,
        currency: _currency,
        billingCycle: _cycle,
        creditCardId: _cardId,
        staticIpId: _ipId,
        nameservers: nameservers,
        mailInboxUrl: _mailInboxUrl.text,
        mailboxEmails: mailboxes,
        mailNotes: _mailNotes.text,
        registryStatus: _registryStatus.text,
        notes: _notes.text,
      );
    } else {
      await repo.updateDomain(
        id: widget.id!,
        name: _name.text,
        registrar: _registrar.text,
        openedOn: _opened == null ? null : formatIso(_opened!),
        expiryDate: _expiry == null ? null : formatIso(_expiry!),
        fee: fee,
        currency: _currency,
        billingCycle: _cycle,
        creditCardId: _cardId,
        staticIpId: _ipId,
        nameservers: nameservers,
        mailInboxUrl: _mailInboxUrl.text,
        mailboxEmails: mailboxes,
        mailNotes: _mailNotes.text,
        registryStatus: _registryStatus.text,
        notes: _notes.text,
      );
    }
    if (mounted) {
      showToast(context, '已保存');
      context.pop();
    }
  }

  Widget _mailboxEditor() {
    return Column(
      children: [
        for (var i = 0; i < _mailboxes.length; i++)
          Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 4, 12),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(child: Text('已知邮箱 ${i + 1}', style: Theme.of(context).textTheme.labelLarge)),
                      IconButton(
                        tooltip: '移除',
                        onPressed: () {
                          setState(() {
                            _mailboxes.removeAt(i).dispose();
                          });
                        },
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                  AppTextField(controller: _mailboxes[i].email, hint: 'name@example.com', keyboardType: TextInputType.emailAddress),
                  const SizedBox(height: 8),
                  AppTextField(controller: _mailboxes[i].assignee, hint: '分配对象（可选）'),
                  const SizedBox(height: 8),
                  AppTextField(controller: _mailboxes[i].notes, hint: '备注（可选）'),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('只读 / 已登记'),
                    value: _mailboxes[i].readonly,
                    onChanged: (v) => setState(() => _mailboxes[i].readonly = v),
                  ),
                ],
              ),
            ),
          ),
        OutlinedButton.icon(
          onPressed: () => setState(() => _mailboxes.add(_MailboxDraft())),
          icon: const Icon(Icons.add),
          label: const Text('添加已知邮箱'),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    final snap = ref.watch(snapshotProvider).asData?.value;
    return Scaffold(
      appBar: AppBar(title: Text(_isNew ? '添加域名' : '编辑域名')),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
          children: [
            const FieldLabel('域名', required: true),
            AppTextField(controller: _name, hint: 'example.com', validator: requiredText, keyboardType: TextInputType.url),
            const FieldLabel('注册商'),
            AppTextField(controller: _registrar, hint: '例如 Cloudflare、Namecheap'),
            const FieldLabel('购买 / 开通日期'),
            DatePickerField(value: _opened, onChanged: (d) => setState(() => _opened = d)),
            const FieldLabel('到期日'),
            DatePickerField(value: _expiry, onChanged: (d) => setState(() => _expiry = d)),
            const FieldLabel('费用'),
            MoneyField(controller: _fee),
            const FieldLabel('币种'),
            CurrencyPicker(value: _currency, onChanged: (v) => setState(() => _currency = v)),
            const FieldLabel('计费周期'),
            CyclePicker(value: _cycle, onChanged: (v) => setState(() => _cycle = v ?? BillingCycle.yearly)),
            const FieldLabel('绑定信用卡'),
            LinkPicker<int>(
              value: _cardId,
              items: [...(snap?.cards.map((c) => c.id) ?? const <int>[])],
              labelOf: (id) { final c = snap!.cardById(id)!; return '${c.nickname}（尾号 ${c.lastFour}）'; },
              onChanged: (v) => setState(() => _cardId = v),
            ),
            const FieldLabel('绑定静态 IP'),
            LinkPicker<int>(
              value: _ipId,
              items: [...(snap?.ips.map((c) => c.id) ?? const <int>[])],
              labelOf: (id) {
                final ip = snap!.ipById(id)!;
                return ip.port == null ? ip.address : '${ip.address}:${ip.port}';
              },
              onChanged: (v) => setState(() => _ipId = v),
            ),
            const FieldLabel('名称服务器（每行一个）'),
            AppTextField(controller: _nameservers, hint: 'ns1.example.com\nns2.example.com', maxLines: 4),
            const FieldLabel('注册状态'),
            AppTextField(controller: _registryStatus, hint: '例如 client transfer prohibited'),
            const FieldLabel('收信入口'),
            AppTextField(controller: _mailInboxUrl, hint: 'https://mail.example.com/', keyboardType: TextInputType.url),
            const FieldLabel('收信说明'),
            AppTextField(controller: _mailNotes, hint: '例如：catch-all，所列邮箱不是完整清单', maxLines: 3),
            const FieldLabel('已知邮箱（不是完整清单）'),
            _mailboxEditor(),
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
