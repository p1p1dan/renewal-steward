import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/dates.dart';
import '../../core/enums.dart';
import '../../core/money.dart';
import '../../providers.dart';
import '../forms/common_fields.dart';
import 'confirm.dart';

Future<bool> showRenewSheet(
  BuildContext context, {
  required ResourceType type,
  required int id,
  required String title,
  required DateTime? currentExpiry,
  required BillingCycle cycle,
  double? fee,
  MoneyCurrency? currency,
}) async {
  final result = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _RenewBody(
      type: type,
      id: id,
      title: title,
      currentExpiry: currentExpiry,
      cycle: cycle,
      fee: fee,
      currency: currency,
    ),
  );
  return result ?? false;
}

class _RenewBody extends ConsumerStatefulWidget {
  const _RenewBody({
    required this.type,
    required this.id,
    required this.title,
    required this.currentExpiry,
    required this.cycle,
    this.fee,
    this.currency,
  });

  final ResourceType type;
  final int id;
  final String title;
  final DateTime? currentExpiry;
  final BillingCycle cycle;
  final double? fee;
  final MoneyCurrency? currency;

  @override
  ConsumerState<_RenewBody> createState() => _RenewBodyState();
}

class _RenewBodyState extends ConsumerState<_RenewBody> {
  late DateTime _newExpiry;
  late final TextEditingController _amount;
  late MoneyCurrency _currency;
  late final TextEditingController _notes;
  var _writeLedger = true;
  var _busy = false;

  @override
  void initState() {
    super.initState();
    _newExpiry = defaultRenewedExpiry(widget.currentExpiry, widget.cycle);
    _amount = TextEditingController(
      text: widget.fee == null ? '' : (widget.fee! % 1 == 0 ? widget.fee!.toStringAsFixed(0) : widget.fee!.toString()),
    );
    _currency = widget.currency ?? MoneyCurrency.usd;
    _notes = TextEditingController();
  }

  @override
  void dispose() {
    _amount.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _busy = true);
    try {
      final amount = parseMoney(_amount.text);
      await ref.read(repositoryProvider).recordRenewal(
        type: widget.type,
        id: widget.id,
        newExpiry: formatIso(_newExpiry),
        writeLedger: _writeLedger && amount != null && amount > 0,
        amount: amount,
        currency: _currency,
        notes: _notes.text,
      );
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        setState(() => _busy = false);
        showToast(context, '保存失败：$e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('记录续费', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 4),
          Text(
            '${widget.title} · 当前到期 ${widget.currentExpiry == null ? '未填写' : formatIso(widget.currentExpiry!)}',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const FieldLabel('新的到期日', required: true),
          DatePickerField(
            value: _newExpiry,
            allowClear: false,
            onChanged: (d) {
              if (d != null) setState(() => _newExpiry = d);
            },
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('记一笔续费开支'),
            subtitle: const Text('写入本机记账，方便月底对账'),
            value: _writeLedger,
            onChanged: (v) => setState(() => _writeLedger = v),
          ),
          if (_writeLedger) ...[
            const FieldLabel('金额'),
            MoneyField(controller: _amount),
            const FieldLabel('币种'),
            CurrencyPicker(value: _currency, onChanged: (v) => setState(() => _currency = v)),
            const FieldLabel('备注'),
            AppTextField(controller: _notes, hint: '可选'),
          ],
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _busy ? null : _submit,
            child: Text(_busy ? '正在保存…' : '确认续费'),
          ),
        ],
      ),
    );
  }
}
