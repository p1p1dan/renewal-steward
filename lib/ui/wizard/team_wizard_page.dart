import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/card_mask.dart';
import '../../core/dates.dart';
import '../../core/enums.dart';
import '../../core/money.dart';
import '../../providers.dart';
import '../../theme/app_theme.dart';
import '../../core/seats.dart';
import '../forms/common_fields.dart';
import '../forms/seat_emails_field.dart';
import '../widgets/confirm.dart';

class TeamWizardPage extends ConsumerStatefulWidget {
  const TeamWizardPage({super.key});

  @override
  ConsumerState<TeamWizardPage> createState() => _TeamWizardPageState();
}

class _TeamWizardPageState extends ConsumerState<TeamWizardPage> {
  final _page = PageController();
  final _form0 = GlobalKey<FormState>();
  final _form1 = GlobalKey<FormState>();
  final _form2 = GlobalKey<FormState>();
  final _form3 = GlobalKey<FormState>();
  var _step = 0;
  var _busy = false;

  // domain
  var _domainMode = 0; // 0 new, 1 existing
  int? _existingDomainId;
  final _domainName = TextEditingController();
  final _registrar = TextEditingController();
  final _domainFee = TextEditingController();
  DateTime? _domainOpened = today();
  DateTime? _domainExpiry = addMonths(today(), 12);
  MoneyCurrency _domainCurrency = MoneyCurrency.usd;
  BillingCycle _domainCycle = BillingCycle.yearly;

  // card
  var _cardMode = 0;
  int? _existingCardId;
  final _cardNickname = TextEditingController();
  final _cardNumber = TextEditingController();
  CardBrand _brand = CardBrand.other;
  int? _cardMonth;
  int? _cardYear;

  // ip
  var _ipMode = 2; // 0 new, 1 existing, 2 skip
  int? _existingIpId;
  final _ipAddress = TextEditingController();
  final _ipProvider = TextEditingController();
  final _ipRegion = TextEditingController();
  final _ipFee = TextEditingController();
  DateTime? _ipOpened = today();
  DateTime? _ipExpiry = addMonths(today(), 12);
  MoneyCurrency _ipCurrency = MoneyCurrency.usd;
  BillingCycle _ipCycle = BillingCycle.yearly;

  // team
  final _account = TextEditingController();
  final _seats = TextEditingController(text: '5');
  int _seatCount = 5;
  List<String> _emails = [];
  final _teamFee = TextEditingController();
  final _notes = TextEditingController();
  DateTime _teamOpened = today();
  DateTime _teamExpiry = addMonths(today(), 1);
  MoneyCurrency _teamCurrency = MoneyCurrency.usd;
  BillingCycle _teamCycle = BillingCycle.monthly;
  var _recordExpenses = true;

  static const _titles = ['域名', '信用卡', '静态 IP', '账号', '确认'];

  @override
  void dispose() {
    _page.dispose();
    _domainName.dispose();
    _registrar.dispose();
    _domainFee.dispose();
    _cardNickname.dispose();
    _cardNumber.dispose();
    _ipAddress.dispose();
    _ipProvider.dispose();
    _ipRegion.dispose();
    _ipFee.dispose();
    _account.dispose();
    _seats.dispose();
    _teamFee.dispose();
    _notes.dispose();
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

  Future<void> _next() async {
    final form = switch (_step) {
      0 => _form0,
      1 => _form1,
      2 => _form2,
      3 => _form3,
      _ => null,
    };
    if (form != null && !form.currentState!.validate()) return;
    if (_step < 4) {
      setState(() => _step++);
      await _page.animateToPage(_step, duration: const Duration(milliseconds: 280), curve: Curves.easeOutCubic);
    }
  }

  Future<void> _back() async {
    if (_step == 0) {
      context.pop();
      return;
    }
    setState(() => _step--);
    await _page.animateToPage(_step, duration: const Duration(milliseconds: 280), curve: Curves.easeOutCubic);
  }

  Future<void> _submit() async {
    setState(() => _busy = true);
    try {
      await ref.read(repositoryProvider).openClaudeTeamBundle(
        account: _account.text,
        seatCount: clampSeatCount(int.tryParse(_seats.text.trim()) ?? _seatCount),
        seatEmails: _emails,
        teamOpenedOn: formatIso(_teamOpened),
        teamExpiry: formatIso(_teamExpiry),
        teamFee: optionalAmount(_teamFee.text),
        teamCurrency: _teamCurrency,
        teamCycle: _teamCycle,
        teamNotes: _notes.text,
        existingCardId: _cardMode == 1 ? _existingCardId : null,
        newCardNickname: _cardMode == 0 ? _cardNickname.text : null,
        newCardNumber: _cardMode == 0 ? _cardNumber.text : null,
        newCardBrand: _cardMode == 0 ? _brand : null,
        newCardExpiryMonth: _cardMode == 0 ? _cardMonth : null,
        newCardExpiryYear: _cardMode == 0 ? _cardYear : null,
        existingDomainId: _domainMode == 1 ? _existingDomainId : null,
        newDomainName: _domainMode == 0 ? _domainName.text : null,
        newDomainRegistrar: _domainMode == 0 ? _registrar.text : null,
        newDomainOpenedOn: _domainMode == 0 && _domainOpened != null ? formatIso(_domainOpened!) : null,
        newDomainExpiry: _domainMode == 0 && _domainExpiry != null ? formatIso(_domainExpiry!) : null,
        newDomainFee: _domainMode == 0 ? optionalAmount(_domainFee.text) : null,
        newDomainCurrency: _domainCurrency,
        newDomainCycle: _domainCycle,
        existingIpId: _ipMode == 1 ? _existingIpId : null,
        newIpAddress: _ipMode == 0 ? _ipAddress.text : null,
        newIpProvider: _ipMode == 0 ? _ipProvider.text : null,
        newIpRegion: _ipMode == 0 ? _ipRegion.text : null,
        newIpOpenedOn: _ipMode == 0 && _ipOpened != null ? formatIso(_ipOpened!) : null,
        newIpExpiry: _ipMode == 0 && _ipExpiry != null ? formatIso(_ipExpiry!) : null,
        newIpFee: _ipMode == 0 ? optionalAmount(_ipFee.text) : null,
        newIpCurrency: _ipCurrency,
        newIpCycle: _ipCycle,
        recordInitialExpenses: _recordExpenses,
      );
      if (!mounted) return;
      showToast(context, '已开通并建立关联');
      context.go('/teams');
    } catch (e) {
      if (mounted) {
        setState(() => _busy = false);
        showToast(context, '保存失败：$e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final snap = ref.watch(snapshotProvider).asData?.value;
    return Scaffold(
      appBar: AppBar(
        title: const Text('开通一套 Claude Team'),
        leading: IconButton(icon: const Icon(Icons.close), onPressed: () => context.pop()),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Column(
              children: [
                LinearProgressIndicator(value: (_step + 1) / 5, minHeight: 6, borderRadius: BorderRadius.circular(AppStyle.of(context).radiusSm)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text('第 ${_step + 1} / 5 步', style: Theme.of(context).textTheme.labelLarge),
                    const Spacer(),
                    Text(_titles[_step], style: Theme.of(context).textTheme.titleMedium),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: PageView(
              controller: _page,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _stepDomain(snap),
                _stepCard(snap),
                _stepIp(snap),
                _stepTeam(),
                _stepConfirm(snap),
              ],
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Row(
                children: [
                  Expanded(child: OutlinedButton(onPressed: _busy ? null : _back, child: Text(_step == 0 ? '取消' : '上一步'))),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: _busy ? null : (_step == 4 ? _submit : _next),
                      child: Text(_busy ? '正在保存…' : (_step == 4 ? '完成开通' : '下一步')),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _modes(int value, List<(int, String)> items, ValueChanged<int> onChanged) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: SegmentedButton<int>(
        segments: [for (final e in items) ButtonSegment(value: e.$1, label: Text(e.$2))],
        selected: {value},
        onSelectionChanged: (s) => onChanged(s.first),
      ),
    );
  }

  Widget _wrap(GlobalKey<FormState> key, List<Widget> children) {
    return Form(
      key: key,
      child: ListView(padding: const EdgeInsets.fromLTRB(16, 0, 16, 24), children: children),
    );
  }

  Widget _stepDomain(dynamic snap) {
    return _wrap(_form0, [
      const Text('一套 Team 通常对应一个域名。可以新建，也可以选用已经记过的。'),
      const SizedBox(height: 12),
      _modes(_domainMode, const [(0, '新建域名'), (1, '选用已有')], (v) => setState(() => _domainMode = v)),
      if (_domainMode == 1) ...[
        const FieldLabel('选择域名', required: true),
        LinkPicker<int>(
          value: _existingDomainId,
          allowNone: false,
          hint: '请选择',
          items: [...?(snap?.domains.map((d) => d.id))],
          labelOf: (id) => snap!.domainById(id)!.name,
          onChanged: (v) => setState(() => _existingDomainId = v),
        ),
      ] else ...[
        const FieldLabel('域名', required: true),
        AppTextField(controller: _domainName, hint: 'example.com', validator: _domainMode == 0 ? requiredText : null, keyboardType: TextInputType.url),
        const FieldLabel('注册商'),
        AppTextField(controller: _registrar, hint: 'Cloudflare / Namecheap / お名前.com'),
        const FieldLabel('购买日期'),
        DatePickerField(value: _domainOpened, onChanged: (d) => setState(() => _domainOpened = d)),
        const FieldLabel('到期日'),
        DatePickerField(value: _domainExpiry, onChanged: (d) => setState(() => _domainExpiry = d)),
        const FieldLabel('费用'),
        MoneyField(controller: _domainFee),
        const FieldLabel('币种'),
        CurrencyPicker(value: _domainCurrency, onChanged: (v) => setState(() => _domainCurrency = v)),
        const FieldLabel('计费周期'),
        CyclePicker(value: _domainCycle, onChanged: (v) => setState(() => _domainCycle = v ?? BillingCycle.yearly)),
      ],
    ]);
  }

  Widget _stepCard(dynamic snap) {
    final now = DateTime.now();
    return _wrap(_form1, [
      const Text('一张卡对应一套 Team。完整卡号只保存在本机，列表默认掩码。'),
      const SizedBox(height: 12),
      _modes(_cardMode, const [(0, '新建卡'), (1, '选用已有')], (v) => setState(() => _cardMode = v)),
      if (_cardMode == 1) ...[
        const FieldLabel('选择信用卡', required: true),
        LinkPicker<int>(
          value: _existingCardId,
          allowNone: false,
          items: [...?(snap?.cards.map((c) => c.id))],
          labelOf: (id) { final c = snap!.cardById(id)!; return '${c.nickname}（尾号 ${c.lastFour}）'; },
          onChanged: (v) => setState(() => _existingCardId = v),
        ),
      ] else ...[
        const FieldLabel('昵称', required: true),
        AppTextField(controller: _cardNickname, hint: '例如：美国日常卡', validator: _cardMode == 0 ? requiredText : null),
        const FieldLabel('卡号（可选）'),
        AppTextField(
          controller: _cardNumber,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9 ]'))],
          onChanged: (v) {
            final d = digitsOnly(v);
            if (d.length >= 6) {
              final b = CardBrand.detect(d);
              if (b != CardBrand.other) setState(() => _brand = b);
            }
          },
        ),
        const FieldLabel('卡组织'),
        DropdownButtonFormField<CardBrand>(
          // ignore: deprecated_member_use
          value: _brand,
          items: [for (final b in CardBrand.values) DropdownMenuItem(value: b, child: Text(b.label))],
          onChanged: (v) => setState(() => _brand = v ?? CardBrand.other),
        ),
        const FieldLabel('卡面到期（备注）'),
        Row(children: [
          Expanded(
            child: DropdownButtonFormField<int?>(
              // ignore: deprecated_member_use
              value: _cardMonth,
              items: [const DropdownMenuItem(value: null, child: Text('月')), for (var m = 1; m <= 12; m++) DropdownMenuItem(value: m, child: Text('$m 月'))],
              onChanged: (v) => setState(() => _cardMonth = v),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: DropdownButtonFormField<int?>(
              // ignore: deprecated_member_use
              value: _cardYear,
              items: [const DropdownMenuItem(value: null, child: Text('年')), for (var y = now.year; y <= now.year + 15; y++) DropdownMenuItem(value: y, child: Text('$y'))],
              onChanged: (v) => setState(() => _cardYear = v),
            ),
          ),
        ]),
      ],
    ]);
  }

  Widget _stepIp(dynamic snap) {
    return _wrap(_form2, [
      const Text('静态 IP 可选。没有也可以先开通，以后再补绑定。'),
      const SizedBox(height: 12),
      _modes(_ipMode, const [(0, '新建'), (1, '已有'), (2, '跳过')], (v) => setState(() => _ipMode = v)),
      if (_ipMode == 1) ...[
        const FieldLabel('选择静态 IP', required: true),
        LinkPicker<int>(
          value: _existingIpId,
          allowNone: false,
          items: [...?(snap?.ips.map((c) => c.id))],
          labelOf: (id) => snap!.ipById(id)!.address,
          onChanged: (v) => setState(() => _existingIpId = v),
        ),
      ] else if (_ipMode == 0) ...[
        const FieldLabel('IP 地址', required: true),
        AppTextField(controller: _ipAddress, validator: _ipMode == 0 ? requiredText : null),
        const FieldLabel('供应商'),
        AppTextField(controller: _ipProvider),
        const FieldLabel('地区'),
        AppTextField(controller: _ipRegion),
        const FieldLabel('开通日期'),
        DatePickerField(value: _ipOpened, onChanged: (d) => setState(() => _ipOpened = d)),
        const FieldLabel('到期日'),
        DatePickerField(value: _ipExpiry, onChanged: (d) => setState(() => _ipExpiry = d)),
        const FieldLabel('费用'),
        MoneyField(controller: _ipFee),
        const FieldLabel('币种'),
        CurrencyPicker(value: _ipCurrency, onChanged: (v) => setState(() => _ipCurrency = v)),
        const FieldLabel('计费周期'),
        CyclePicker(value: _ipCycle, onChanged: (v) => setState(() => _ipCycle = v ?? BillingCycle.yearly)),
      ],
    ]);
  }

  Widget _stepTeam() {
    return _wrap(_form3, [
      const Text('填写 Claude Team 账号本身的信息。'),
      const FieldLabel('账户（邮箱 / 登录名）', required: true),
      AppTextField(controller: _account, hint: 'team@example.com', validator: requiredText, keyboardType: TextInputType.emailAddress),
      const FieldLabel('席位数量'),
      AppTextField(
        controller: _seats,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        onChanged: (v) => _onSeatCountChanged(v),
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
            message: '减少席位会去掉后面 $dropped 个已填邮箱。确定要继续吗？',
          );
          return ok;
        },
      ),
      const FieldLabel('开通日期'),
      DatePickerField(value: _teamOpened, allowClear: false, onChanged: (d) { if (d != null) setState(() => _teamOpened = d); }),
      const FieldLabel('订阅到期 / 续费日'),
      DatePickerField(value: _teamExpiry, allowClear: false, onChanged: (d) { if (d != null) setState(() => _teamExpiry = d); }),
      const FieldLabel('订阅费用'),
      MoneyField(controller: _teamFee),
      const FieldLabel('币种'),
      CurrencyPicker(value: _teamCurrency, onChanged: (v) => setState(() => _teamCurrency = v)),
      const FieldLabel('计费周期'),
      CyclePicker(value: _teamCycle, onChanged: (v) => setState(() => _teamCycle = v ?? BillingCycle.monthly)),
      const FieldLabel('备注'),
      AppTextField(controller: _notes, maxLines: 2),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: const Text('同时记下开通开支'),
        subtitle: const Text('按上面填写的域名 / IP / 订阅费用各记一笔支出'),
        value: _recordExpenses,
        onChanged: (v) => setState(() => _recordExpenses = v),
      ),
    ]);
  }

  Widget _stepConfirm(dynamic snap) {
    String domainLabel() {
      if (_domainMode == 1) {
        return snap?.domainById(_existingDomainId)?.name ?? '（请选择已有域名）';
      }
      return _domainName.text.trim().isEmpty ? '（未填）' : _domainName.text.trim();
    }

    String cardLabel() {
      if (_cardMode == 1) {
        final c = snap?.cardById(_existingCardId);
        return c == null ? '（请选择已有卡）' : '${c.nickname}（尾号 ${c.lastFour}）';
      }
      final nick = _cardNickname.text.trim();
      final four = lastFourOf(_cardNumber.text);
      return nick.isEmpty ? '（未填）' : (four.isEmpty ? nick : '$nick · 尾号 $four');
    }

    String ipLabel() {
      if (_ipMode == 2) return '跳过';
      if (_ipMode == 1) return snap?.ipById(_existingIpId)?.address ?? '（请选择）';
      return _ipAddress.text.trim().isEmpty ? '（未填）' : _ipAddress.text.trim();
    }

    Widget row(String k, String v) => ListTile(
      dense: true,
      title: Text(k, style: Theme.of(context).textTheme.bodySmall),
      subtitle: Text(v, style: Theme.of(context).textTheme.titleMedium),
    );

    final teamFee = optionalAmount(_teamFee.text);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      children: [
        const Text('请确认以下信息。完成后会建立绑定关系，并可一键跳到账号列表。'),
        const SizedBox(height: 8),
        Card(child: Column(children: [
          row('域名', domainLabel()),
          row('信用卡', cardLabel()),
          row('静态 IP', ipLabel()),
          row('账户', _account.text.trim().isEmpty ? '（未填）' : _account.text.trim()),
          row('席位', '$_seatCount'),
          row('席位邮箱', () {
            final filled = [for (final e in _emails) if (e.trim().isNotEmpty) e.trim()];
            if (filled.isEmpty) return '未填写';
            return filled.join('、');
          }()),
          row('订阅到期', formatIso(_teamExpiry)),
          row('订阅费用', teamFee == null ? '未填' : '${formatMoney(teamFee, _teamCurrency)} / ${_teamCycle.label}'),
          row('记开通开支', _recordExpenses ? '是' : '否'),
        ])),
      ],
    );
  }
}
