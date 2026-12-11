import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/dates.dart';
import '../../core/enums.dart';
import '../../core/mailboxes.dart';
import '../../core/proxy_endpoint.dart';
import '../../providers.dart';
import '../forms/common_fields.dart';
import '../widgets/confirm.dart';

class IpEditPage extends ConsumerStatefulWidget {
  const IpEditPage({super.key, this.id});
  final int? id;
  @override
  ConsumerState<IpEditPage> createState() => _IpEditPageState();
}

class _IpEditPageState extends ConsumerState<IpEditPage> {
  final _form = GlobalKey<FormState>();
  final _proxyLine = TextEditingController();
  final _address = TextEditingController();
  final _port = TextEditingController();
  final _username = TextEditingController();
  final _password = TextEditingController();
  final _provider = TextEditingController();
  final _region = TextEditingController();
  final _planType = TextEditingController();
  final _bandwidth = TextEditingController();
  final _protocol = TextEditingController();
  final _fee = TextEditingController();
  final _linkedEmail = TextEditingController();
  final _notes = TextEditingController();
  DateTime? _opened;
  DateTime? _expiry;
  MoneyCurrency _currency = MoneyCurrency.usd;
  BillingCycle _cycle = BillingCycle.yearly;
  int? _serverId;
  int? _domainId;
  var _ready = false;
  var _suppressProxyCallback = false;
  var _proxyLineLen = 0;
  String? _pendingProxyPaste;
  bool get _isNew => widget.id == null;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.id != null) {
        final e = ref.read(snapshotProvider).asData?.value.ipById(widget.id!);
        if (e != null) {
          _address.text = e.address;
          _port.text = e.port?.toString() ?? '';
          _username.text = e.username;
          _password.text = e.password;
          _provider.text = e.provider;
          _region.text = e.region;
          _planType.text = e.planType;
          _bandwidth.text = e.bandwidth;
          _protocol.text = e.protocol;
          _fee.text = e.fee?.toString() ?? '';
          _linkedEmail.text = e.linkedEmail;
          _notes.text = e.notes;
          _opened = parseIsoDate(e.openedOn);
          _expiry = parseIsoDate(e.expiryDate);
          _currency = MoneyCurrency.fromCode(e.currency);
          _cycle = BillingCycle.fromName(e.billingCycle);
          _serverId = e.serverId;
          _domainId = e.domainId;
        }
      }
      setState(() => _ready = true);
    });
  }

  @override
  void dispose() {
    _pendingProxyPaste = null;
    _proxyLine.dispose();
    _address.dispose();
    _port.dispose();
    _username.dispose();
    _password.dispose();
    _provider.dispose();
    _region.dispose();
    _planType.dispose();
    _bandwidth.dispose();
    _protocol.dispose();
    _fee.dispose();
    _linkedEmail.dispose();
    _notes.dispose();
    super.dispose();
  }

  String? _portValidator(String? value) {
    final t = (value ?? '').trim();
    if (t.isEmpty) return null;
    if (parsePort(t) == null) return '端口需为 1–65535 的整数';
    return null;
  }

  void _onProxyLineChanged(String value) {
    if (_suppressProxyCallback) return;
    final delta = value.length - _proxyLineLen;
    _proxyLineLen = value.length;
    if (delta <= 1 || value.trim().isEmpty) return;
    _pendingProxyPaste = value;
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _flushPendingProxyPaste(),
    );
  }

  void _flushPendingProxyPaste() {
    final snapshot = _pendingProxyPaste;
    _pendingProxyPaste = null;
    if (!mounted || snapshot == null || _proxyLine.text != snapshot) return;
    final parsed = _takeProxyLine(snapshot);
    if (parsed == null) {
      if (_looksLikeProxyAttempt(snapshot)) {
        showToast(context, '无法识别这串代理地址');
      }
      return;
    }
    showToast(context, '已填入${_filledSummary(parsed)}');
  }

  void _parseProxyLine() {
    _pendingProxyPaste = null;
    final raw = _proxyLine.text;
    if (raw.trim().isEmpty) {
      showToast(context, '请先粘贴或输入代理地址');
      return;
    }
    final parsed = _takeProxyLine(raw);
    if (parsed == null) {
      showToast(context, '无法识别这串代理地址');
      return;
    }
    showToast(context, '已填入${_filledSummary(parsed)}');
  }

  /// Writes a recognized line into the existing fields.
  /// Returns null without changing those fields when [raw] does not parse.
  ParsedProxyEndpoint? _takeProxyLine(String raw) {
    final parsed = parseProxyEndpoint(raw);
    if (parsed == null) return null;
    _writeParsed(parsed);
    return parsed;
  }

  void _writeParsed(ParsedProxyEndpoint parsed) {
    _address.text = parsed.host;
    _port.text = parsed.port.toString();
    if (parsed.protocol != null) _protocol.text = parsed.protocol!;
    if (parsed.hasAuth) {
      _username.text = parsed.username;
      _password.text = parsed.password;
    }
    _suppressProxyCallback = true;
    _proxyLine.clear();
    _proxyLineLen = 0;
    _suppressProxyCallback = false;
  }

  String _filledSummary(ParsedProxyEndpoint parsed) {
    final parts = <String>[
      if (parsed.protocol != null) '协议',
      '地址',
      '端口',
      if (parsed.hasAuth) '登录信息',
    ];
    return parts.join('、');
  }

  bool _looksLikeProxyAttempt(String raw) {
    final text = raw.trim();
    if (text.contains('://') || text.contains('@')) return true;
    return ':'.allMatches(text).length >= 2;
  }

  Future<void> _save() async {
    if (_proxyLine.text.trim().isNotEmpty) {
      final parsed = parseProxyEndpoint(_proxyLine.text);
      if (parsed == null) {
        showToast(context, '无法识别这串代理地址');
        return;
      }
      _writeParsed(parsed);
    }
    if (!_form.currentState!.validate()) return;
    final repo = ref.read(repositoryProvider);
    final fee = optionalAmount(_fee.text);
    final opened = _opened == null ? null : formatIso(_opened!);
    final expiry = _expiry == null ? null : formatIso(_expiry!);
    final port = parsePort(_port.text);
    if (_isNew) {
      await repo.addStaticIp(
        address: _address.text,
        provider: _provider.text,
        region: _region.text,
        openedOn: opened,
        expiryDate: expiry,
        fee: fee,
        currency: _currency,
        billingCycle: _cycle,
        serverId: _serverId,
        domainId: _domainId,
        linkedEmail: _linkedEmail.text,
        port: port,
        username: _username.text,
        password: _password.text,
        planType: _planType.text,
        bandwidth: _bandwidth.text,
        protocol: _protocol.text,
        notes: _notes.text,
      );
    } else {
      await repo.updateStaticIp(
        id: widget.id!,
        address: _address.text,
        provider: _provider.text,
        region: _region.text,
        openedOn: opened,
        expiryDate: expiry,
        fee: fee,
        currency: _currency,
        billingCycle: _cycle,
        serverId: _serverId,
        domainId: _domainId,
        linkedEmail: _linkedEmail.text,
        port: port,
        username: _username.text,
        password: _password.text,
        planType: _planType.text,
        bandwidth: _bandwidth.text,
        protocol: _protocol.text,
        notes: _notes.text,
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
    return Scaffold(
      appBar: AppBar(title: Text(_isNew ? '添加静态 IP' : '编辑静态 IP')),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
          children: [
            const FieldLabel('粘贴代理地址'),
            AppTextField(
              controller: _proxyLine,
              hint: 'socks5://主机:端口:用户名:密码',
              maxLines: 3,
              keyboardType: TextInputType.visiblePassword,
              autocorrect: false,
              enableSuggestions: false,
              onChanged: _onProxyLineChanged,
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: _parseProxyLine,
              child: const Text('解析并填入'),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                '粘贴整串会自动填入下方字段，也可点「解析并填入」。之后仍可手改再保存。',
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: Theme.of(context).hintColor),
              ),
            ),
            const FieldLabel('IP 地址', required: true),
            AppTextField(controller: _address, hint: 'IPv4 或 IPv6', validator: requiredText, keyboardType: TextInputType.visiblePassword),
            const FieldLabel('端口'),
            AppTextField(controller: _port, hint: '例如 22、1337', keyboardType: TextInputType.number, validator: _portValidator),
            const FieldLabel('登录用户名'),
            AppTextField(controller: _username, hint: '可选'),
            const FieldLabel('登录密码'),
            AppTextField(controller: _password, hint: '保存后在详情页点按查看', obscureText: true),
            const FieldLabel('供应商'),
            AppTextField(controller: _provider, hint: '例如 Vultr、Cloudie'),
            const FieldLabel('地区'),
            AppTextField(controller: _region, hint: '例如东京、新加坡'),
            const FieldLabel('类型'),
            AppTextField(controller: _planType, hint: '套餐或线路类型'),
            const FieldLabel('带宽'),
            AppTextField(controller: _bandwidth, hint: '例如 20 Mbps'),
            const FieldLabel('协议'),
            AppTextField(controller: _protocol, hint: '例如 HTTP、SOCKS5'),
            const FieldLabel('购入时间'),
            DatePickerField(value: _opened, onChanged: (d) => setState(() => _opened = d)),
            const FieldLabel('到期日'),
            DatePickerField(value: _expiry, onChanged: (d) => setState(() => _expiry = d)),
            const FieldLabel('费用'),
            MoneyField(controller: _fee),
            const FieldLabel('币种'),
            CurrencyPicker(value: _currency, onChanged: (v) => setState(() => _currency = v)),
            const FieldLabel('计费周期'),
            CyclePicker(value: _cycle, onChanged: (v) => setState(() => _cycle = v ?? BillingCycle.yearly)),
            const FieldLabel('绑定服务器'),
            LinkPicker<int>(
              value: _serverId,
              items: [...(snap?.servers.map((s) => s.id) ?? const <int>[])],
              labelOf: (id) => snap!.serverById(id)!.name,
              onChanged: (v) => setState(() => _serverId = v),
            ),
            const FieldLabel('关联域名'),
            LinkPicker<int>(
              value: _domainId,
              items: [...(snap?.domains.map((s) => s.id) ?? const <int>[])],
              labelOf: (id) => snap!.domainById(id)!.name,
              onChanged: (v) => setState(() => _domainId = v),
            ),
            const FieldLabel('关联邮箱'),
            AppTextField(controller: _linkedEmail, hint: '用于和域名邮箱、Claude Team 对应', keyboardType: TextInputType.emailAddress),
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
