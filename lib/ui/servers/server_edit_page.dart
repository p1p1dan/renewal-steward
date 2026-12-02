
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/dates.dart';
import '../../core/enums.dart';
import '../../providers.dart';
import '../forms/common_fields.dart';
import '../widgets/confirm.dart';

class ServerEditPage extends ConsumerStatefulWidget {
  const ServerEditPage({super.key, this.id});
  final int? id;
  @override
  ConsumerState<ServerEditPage> createState() => _ServerEditPageState();
}

class _ServerEditPageState extends ConsumerState<ServerEditPage> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _provider = TextEditingController();
  final _ip = TextEditingController();
  final _region = TextEditingController();
  final _specs = TextEditingController();
  final _panel = TextEditingController();
  final _fee = TextEditingController();
  final _notes = TextEditingController();
  DateTime? _opened;
  DateTime? _expiry;
  MoneyCurrency _currency = MoneyCurrency.usd;
  BillingCycle _cycle = BillingCycle.yearly;
  var _ready = false;
  bool get _isNew => widget.id == null;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.id != null) {
        final e = ref.read(snapshotProvider).asData?.value.serverById(widget.id!);
        if (e != null) {
          _name.text = e.name; _provider.text = e.provider; _ip.text = e.primaryIp;
          _region.text = e.region; _specs.text = e.specs; _panel.text = e.panelUrl ?? '';
          _fee.text = e.fee?.toString() ?? ''; _notes.text = e.notes;
          _opened = parseIsoDate(e.openedOn); _expiry = parseIsoDate(e.expiryDate);
          _currency = MoneyCurrency.fromCode(e.currency); _cycle = BillingCycle.fromName(e.billingCycle);
        }
      }
      setState(() => _ready = true);
    });
  }

  @override
  void dispose() {
    _name.dispose(); _provider.dispose(); _ip.dispose(); _region.dispose();
    _specs.dispose(); _panel.dispose(); _fee.dispose(); _notes.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final repo = ref.read(repositoryProvider);
    final fee = optionalAmount(_fee.text);
    final opened = _opened == null ? null : formatIso(_opened!);
    final expiry = _expiry == null ? null : formatIso(_expiry!);
    if (_isNew) {
      await repo.addServer(name: _name.text, provider: _provider.text, primaryIp: _ip.text, region: _region.text, specs: _specs.text, panelUrl: _panel.text, openedOn: opened, expiryDate: expiry, fee: fee, currency: _currency, billingCycle: _cycle, notes: _notes.text);
    } else {
      await repo.updateServer(id: widget.id!, name: _name.text, provider: _provider.text, primaryIp: _ip.text, region: _region.text, specs: _specs.text, panelUrl: _panel.text, openedOn: opened, expiryDate: expiry, fee: fee, currency: _currency, billingCycle: _cycle, notes: _notes.text);
    }
    if (mounted) { showToast(context, '已保存'); context.pop(); }
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    return Scaffold(
      appBar: AppBar(title: Text(_isNew ? '添加服务器' : '编辑服务器')),
      body: Form(key: _form, child: ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 40), children: [
        const FieldLabel('名称', required: true),
        AppTextField(controller: _name, hint: '例如：东京主节点', validator: requiredText),
        const FieldLabel('供应商'),
        AppTextField(controller: _provider, hint: '例如 Vultr、Hetzner'),
        const FieldLabel('主 IP'),
        AppTextField(controller: _ip, hint: '可填写公网 IP，也可在静态 IP 里绑定'),
        const FieldLabel('地区'),
        AppTextField(controller: _region),
        const FieldLabel('配置摘要'),
        AppTextField(controller: _specs, hint: '例如 4 vCPU / 8 GB'),
        const FieldLabel('面板 / 管理地址'),
        AppTextField(controller: _panel, hint: 'https://…', keyboardType: TextInputType.url),
        const FieldLabel('开通日期'),
        DatePickerField(value: _opened, onChanged: (d) => setState(() => _opened = d)),
        const FieldLabel('到期日'),
        DatePickerField(value: _expiry, onChanged: (d) => setState(() => _expiry = d)),
        const FieldLabel('费用'),
        MoneyField(controller: _fee),
        const FieldLabel('币种'),
        CurrencyPicker(value: _currency, onChanged: (v) => setState(() => _currency = v)),
        const FieldLabel('计费周期'),
        CyclePicker(value: _cycle, onChanged: (v) => setState(() => _cycle = v ?? BillingCycle.yearly)),
        const FieldLabel('备注'),
        AppTextField(controller: _notes, maxLines: 3),
        const SizedBox(height: 24),
        FilledButton(onPressed: _save, child: const Text('保存')),
      ])),
    );
  }
}
