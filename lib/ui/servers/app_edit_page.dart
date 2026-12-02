
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/dates.dart';
import '../../core/enums.dart';
import '../../core/money.dart';
import '../../providers.dart';
import '../forms/common_fields.dart';
import '../widgets/confirm.dart';

class AppEditPage extends ConsumerStatefulWidget {
  const AppEditPage({super.key, this.id, this.serverId});
  final int? id;
  final int? serverId;
  @override
  ConsumerState<AppEditPage> createState() => _AppEditPageState();
}

class _AppEditPageState extends ConsumerState<AppEditPage> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _url = TextEditingController();
  final _desc = TextEditingController();
  final _fee = TextEditingController();
  final _notes = TextEditingController();
  DateTime? _expiry;
  MoneyCurrency? _currency;
  BillingCycle? _cycle;
  late int _serverId;
  var _ready = false;
  bool get _isNew => widget.id == null;

  @override
  void initState() {
    super.initState();
    _serverId = widget.serverId ?? 0;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.id != null) {
        final e = ref.read(snapshotProvider).asData?.value.appById(widget.id!);
        if (e != null) {
          _serverId = e.serverId;
          _name.text = e.name; _url.text = e.url ?? ''; _desc.text = e.description;
          _fee.text = e.fee?.toString() ?? ''; _notes.text = e.notes;
          _expiry = parseIsoDate(e.expiryDate);
          _currency = e.currency == null ? null : MoneyCurrency.fromCode(e.currency);
          _cycle = e.billingCycle == null ? null : BillingCycle.fromName(e.billingCycle);
        }
      }
      setState(() => _ready = true);
    });
  }

  @override
  void dispose() {
    _name.dispose(); _url.dispose(); _desc.dispose(); _fee.dispose(); _notes.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    if (_serverId == 0) { showToast(context, '缺少所属服务器'); return; }
    final repo = ref.read(repositoryProvider);
    final fee = optionalAmount(_fee.text);
    final expiry = _expiry == null ? null : formatIso(_expiry!);
    if (_isNew) {
      await repo.addDeployedApp(serverId: _serverId, name: _name.text, url: _url.text, description: _desc.text, expiryDate: expiry, fee: fee, currency: _currency, billingCycle: _cycle, notes: _notes.text);
    } else {
      await repo.updateDeployedApp(id: widget.id!, serverId: _serverId, name: _name.text, url: _url.text, description: _desc.text, expiryDate: expiry, fee: fee, currency: _currency, billingCycle: _cycle, notes: _notes.text);
    }
    if (mounted) { showToast(context, '已保存'); context.pop(); }
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    return Scaffold(
      appBar: AppBar(title: Text(_isNew ? '添加部署应用' : '编辑部署应用')),
      body: Form(key: _form, child: ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 40), children: [
        const FieldLabel('名称', required: true),
        AppTextField(controller: _name, hint: '例如：客户合同门户', validator: requiredText),
        const FieldLabel('访问地址'),
        AppTextField(controller: _url, hint: 'https://…', keyboardType: TextInputType.url),
        const FieldLabel('说明'),
        AppTextField(controller: _desc, maxLines: 2),
        const FieldLabel('授权 / 证书到期日（可选）'),
        DatePickerField(value: _expiry, onChanged: (d) => setState(() => _expiry = d)),
        const FieldLabel('续费费用（可选）'),
        MoneyField(controller: _fee),
        const FieldLabel('币种'),
        DropdownButtonFormField<MoneyCurrency?>(
          // ignore: deprecated_member_use
          value: _currency,
          items: [
            const DropdownMenuItem(value: null, child: Text('无')),
            for (final c in sortCurrencies(MoneyCurrency.values)) DropdownMenuItem(value: c, child: Text(c.label)),
          ],
          onChanged: (v) => setState(() => _currency = v),
        ),
        const FieldLabel('计费周期'),
        CyclePicker(value: _cycle, allowNull: true, onChanged: (v) => setState(() => _cycle = v)),
        const FieldLabel('备注'),
        AppTextField(controller: _notes, maxLines: 3),
        const SizedBox(height: 24),
        FilledButton(onPressed: _save, child: const Text('保存')),
      ])),
    );
  }
}
