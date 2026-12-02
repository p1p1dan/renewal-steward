import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/dates.dart';
import '../../core/enums.dart';
import '../../data/app_database.dart';
import '../../providers.dart';
import '../forms/common_fields.dart';
import '../widgets/confirm.dart';

class LedgerEditPage extends ConsumerStatefulWidget {
  const LedgerEditPage({
    super.key,
    this.id,
    this.presetType,
    this.presetId,
    this.presetCategory,
  });

  final int? id;
  final String? presetType;
  final int? presetId;
  final String? presetCategory;

  @override
  ConsumerState<LedgerEditPage> createState() => _LedgerEditPageState();
}

class _LedgerEditPageState extends ConsumerState<LedgerEditPage> {
  final _form = GlobalKey<FormState>();
  final _amount = TextEditingController();
  final _originalAmount = TextEditingController();
  final _notes = TextEditingController();
  LedgerType _type = LedgerType.expense;
  LedgerCadence _cadence = LedgerCadence.recurring;
  String _category = LedgerCategories.otherExpense;
  DateTime _date = today();
  MoneyCurrency? _originalCurrency;
  ResourceType? _linkedType;
  int? _linkedId;
  var _isEstimate = false;
  var _ready = false;
  String? _amountError;
  bool get _isNew => widget.id == null;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final settings = ref.read(settingsProvider);
      final snap = ref.read(snapshotProvider).asData?.value;
      if (widget.id != null) {
        final e = snap?.ledger.where((x) => x.id == widget.id).firstOrNull;
        if (e != null) {
          _type = LedgerType.fromName(e.type);
          _cadence = LedgerCadence.fromName(e.cadence);
          _category = e.category.isEmpty ? _defaultCategory() : e.category;
          _amount.text = e.amount.toString();
          _notes.text = e.notes;
          _date = parseIsoDate(e.date) ?? today();
          _originalCurrency = MoneyCurrency.fromCode(e.currency);
          if (_originalCurrency == settings.displayCurrency) {
            _originalCurrency = null;
          } else {
            _originalAmount.text = e.amount.toString();
            final converted = settings.fxTable.convert(e.amount, MoneyCurrency.fromCode(e.currency), settings.displayCurrency);
            _amount.text = converted.toString();
          }
          _linkedType = ResourceType.fromName(e.linkedType);
          _linkedId = e.linkedId;
          _isEstimate = e.isEstimate;
        }
      } else {
        if (widget.presetType != null) {
          _linkedType = ResourceType.fromName(widget.presetType);
          _linkedId = widget.presetId;
        }
        if (widget.presetCategory != null && widget.presetCategory!.isNotEmpty) {
          _category = widget.presetCategory!;
        } else {
          _category = _defaultCategory();
        }
      }
      setState(() => _ready = true);
    });
  }

  String _defaultCategory() =>
      _type == LedgerType.income ? LedgerCategories.otherIncome : LedgerCategories.otherExpense;

  @override
  void dispose() {
    _amount.dispose();
    _originalAmount.dispose();
    _notes.dispose();
    super.dispose();
  }

  List<LedgerCategory> _cats() {
    final snap = ref.read(snapshotProvider).asData?.value;
    final list = [...?(snap?.categories.where((c) => !c.isDisabled && CategoryApplies.fromName(c.appliesTo).matches(_type)))];
    if (list.isEmpty) {
      return const [];
    }
    return list;
  }

  Future<void> _save() async {
    final settings = ref.read(settingsProvider);
    final display = settings.displayCurrency;
    final entered = optionalAmount(_amount.text);
    if (entered == null || entered <= 0) {
      setState(() => _amountError = '请填写有效金额');
      return;
    }
    setState(() => _amountError = null);
    MoneyCurrency currency;
    double amount;
    if (_originalCurrency != null && _originalCurrency != display) {
      final original = optionalAmount(_originalAmount.text);
      if (original != null && original > 0) {
        currency = _originalCurrency!;
        amount = original;
      } else {
        currency = display;
        amount = entered;
      }
    } else {
      currency = display;
      amount = entered;
    }
    final repo = ref.read(repositoryProvider);
    if (_isNew) {
      await repo.addLedgerEntry(
        type: _type,
        amount: amount,
        currency: currency,
        date: formatIso(_date),
        category: _category,
        linkedType: _linkedType,
        linkedId: _linkedId,
        notes: _notes.text,
        cadence: _cadence,
        isEstimate: _isEstimate,
      );
    } else {
      await repo.updateLedgerEntry(
        id: widget.id!,
        type: _type,
        amount: amount,
        currency: currency,
        date: formatIso(_date),
        category: _category,
        linkedType: _linkedType,
        linkedId: _linkedId,
        notes: _notes.text,
        cadence: _cadence,
        isEstimate: _isEstimate,
      );
    }
    if (mounted) {
      showToast(context, '已保存');
      context.pop();
    }
  }

  Future<void> _delete() async {
    final ok = await confirmAction(
      context,
      title: '删除这笔记录？',
      message: '删除后无法从这里恢复，除非你有备份。',
      confirmLabel: '删除',
      destructive: true,
    );
    if (!ok || !mounted) return;
    await ref.read(repositoryProvider).deleteLedgerEntry(widget.id!);
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    final snap = ref.watch(snapshotProvider).asData?.value;
    final display = ref.watch(settingsProvider).displayCurrency;
    final cats = _cats();
    final names = cats.isEmpty ? LedgerCategories.forType(_type) : [for (final c in cats) c.name];
    if (!names.contains(_category) && names.isNotEmpty) {
      // keep custom historical name visible
    }
    final shown = names.contains(_category) ? names : [...names, _category];

    List<(int, String)> linkItems = [];
    if (_linkedType != null && snap != null) {
      switch (_linkedType!) {
        case ResourceType.creditCard:
          linkItems = [for (final e in snap.cards) (e.id, '${e.nickname}（尾号 ${e.lastFour}）')];
        case ResourceType.domain:
          linkItems = [for (final e in snap.domains) (e.id, e.name)];
        case ResourceType.staticIp:
          linkItems = [for (final e in snap.ips) (e.id, e.address)];
        case ResourceType.server:
          linkItems = [for (final e in snap.servers) (e.id, e.name)];
        case ResourceType.deployedApp:
          linkItems = [for (final e in snap.apps) (e.id, e.name)];
        case ResourceType.claudeTeam:
          linkItems = [
            for (final e in snap.managedTeams) (e.id, e.account),
            for (final e in snap.joinedSeats)
              (e.id, '加入的席位 ${e.workspaceName.trim().isEmpty ? e.account : e.workspaceName}'),
          ];
        case ResourceType.subscription:
          linkItems = [for (final e in snap.subscriptions) (e.id, e.name)];
      }
    }

    Widget segmented<T>({required T value, required List<(T, String)> options, required ValueChanged<T> onChanged}) {
      return Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final o in options)
            ChoiceChip(
              label: Text(o.$2),
              selected: value == o.$1,
              onSelected: (_) => onChanged(o.$1),
            ),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('记一笔'),
        leading: TextButton(onPressed: () => context.pop(), child: const Text('取消')),
        leadingWidth: 72,
        actions: [
          if (!_isNew)
            TextButton(onPressed: _delete, child: const Text('删除')),
        ],
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
          children: [
            const FieldLabel('方向', required: true),
            segmented(
              value: _type,
              options: const [(LedgerType.expense, '支出'), (LedgerType.income, '收入')],
              onChanged: (v) => setState(() {
                _type = v;
                if (!LedgerCategories.forType(_type).contains(_category) &&
                    !cats.any((c) => c.name == _category && CategoryApplies.fromName(c.appliesTo).matches(_type))) {
                  _category = _defaultCategory();
                }
              }),
            ),
            const FieldLabel('周期', required: true),
            segmented(
              value: _cadence,
              options: const [(LedgerCadence.recurring, '周期性'), (LedgerCadence.oneOff, '按笔')],
              onChanged: (v) => setState(() => _cadence = v),
            ),
            const FieldLabel('分类', required: true),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final name in shown)
                  ChoiceChip(
                    label: Text(name),
                    selected: _category == name,
                    onSelected: (_) => setState(() => _category = name),
                  ),
                ActionChip(
                  label: const Text('新建分类'),
                  onPressed: () async {
                    final created = await context.push<String>('/ledger/categories');
                    if (created != null && created.isNotEmpty && mounted) {
                      setState(() => _category = created);
                    }
                  },
                ),
              ],
            ),
            FieldLabel('金额（${display.code}）', required: true),
            MoneyField(controller: _amount),
            if (_amountError != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(_amountError!, style: TextStyle(color: Theme.of(context).colorScheme.error, fontSize: 14)),
              ),
            const FieldLabel('原币种（可选）'),
            CurrencyPicker(
              value: _originalCurrency ?? display,
              onChanged: (v) => setState(() => _originalCurrency = v == display ? null : v),
            ),
            if (_originalCurrency != null && _originalCurrency != display) ...[
              FieldLabel('原币金额（${_originalCurrency!.code}）'),
              MoneyField(controller: _originalAmount),
            ],
            const FieldLabel('日期', required: true),
            DatePickerField(value: _date, allowClear: false, onChanged: (d) { if (d != null) setState(() => _date = d); }),
            const FieldLabel('摘要'),
            AppTextField(controller: _notes, hint: '可选说明', maxLines: 2),
            const FieldLabel('关联资源（可选）'),
            DropdownButtonFormField<ResourceType?>(
              // ignore: deprecated_member_use
              value: _linkedType,
              items: [
                const DropdownMenuItem(value: null, child: Text('不关联')),
                for (final t in ResourceType.values)
                  DropdownMenuItem(value: t, child: Text(t == ResourceType.claudeTeam ? '团队或席位' : t.label)),
              ],
              onChanged: (v) => setState(() { _linkedType = v; _linkedId = null; }),
            ),
            if (_linkedType != null) ...[
              const FieldLabel('选择具体资源'),
              LinkPicker<int>(
                value: _linkedId,
                items: [for (final e in linkItems) e.$1],
                labelOf: (id) => linkItems.firstWhere((e) => e.$1 == id, orElse: () => (id, '#$id')).$2,
                onChanged: (v) => setState(() => _linkedId = v),
              ),
            ],
            const FieldLabel('账性'),
            segmented(
              value: _isEstimate,
              options: const [(false, '正账'), (true, '估算')],
              onChanged: (v) => setState(() => _isEstimate = v),
            ),
            const SizedBox(height: 24),
            FilledButton(onPressed: _save, child: const Text('保存')),
          ],
        ),
      ),
    );
  }
}
