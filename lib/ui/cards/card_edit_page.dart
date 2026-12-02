import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/card_mask.dart';
import '../../core/enums.dart';
import '../../providers.dart';
import '../forms/common_fields.dart';
import '../widgets/confirm.dart';

class CardEditPage extends ConsumerStatefulWidget {
  const CardEditPage({super.key, this.id});

  final int? id;

  @override
  ConsumerState<CardEditPage> createState() => _CardEditPageState();
}

class _CardEditPageState extends ConsumerState<CardEditPage> {
  final _form = GlobalKey<FormState>();
  final _nickname = TextEditingController();
  final _number = TextEditingController();
  final _lastFour = TextEditingController();
  final _notes = TextEditingController();
  CardBrand _brand = CardBrand.other;
  int? _month;
  int? _year;
  var _ready = false;

  bool get _isNew => widget.id == null;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _hydrate());
  }

  void _hydrate() {
    if (widget.id != null) {
      final card = ref.read(snapshotProvider).asData?.value.cardById(widget.id!);
      if (card != null) {
        _nickname.text = card.nickname;
        _number.text = groupCardNumber(card.fullNumber);
        _lastFour.text = card.lastFour;
        _notes.text = card.notes;
        _brand = CardBrand.fromName(card.brand);
        _month = card.expiryMonth;
        _year = card.expiryYear;
      }
    }
    setState(() => _ready = true);
  }

  @override
  void dispose() {
    _nickname.dispose();
    _number.dispose();
    _lastFour.dispose();
    _notes.dispose();
    super.dispose();
  }

  void _onNumberChanged(String v) {
    final d = digitsOnly(v);
    if (d.length >= 4) _lastFour.text = lastFourOf(d);
    if (d.length >= 6) {
      final detected = CardBrand.detect(d);
      if (detected != CardBrand.other) _brand = detected;
    }
    setState(() {});
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final repo = ref.read(repositoryProvider);
    try {
      if (_isNew) {
        await repo.addCreditCard(
          nickname: _nickname.text,
          fullNumber: _number.text,
          lastFour: _lastFour.text,
          brand: _brand,
          expiryMonth: _month,
          expiryYear: _year,
          notes: _notes.text,
        );
      } else {
        await repo.updateCreditCard(
          id: widget.id!,
          nickname: _nickname.text,
          fullNumber: _number.text,
          lastFour: _lastFour.text,
          brand: _brand,
          expiryMonth: _month,
          expiryYear: _year,
          notes: _notes.text,
        );
      }
      if (mounted) {
        showToast(context, '已保存');
        context.pop();
      }
    } catch (e) {
      if (mounted) showToast(context, '保存失败：$e');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final now = DateTime.now();
    return Scaffold(
      appBar: AppBar(title: Text(_isNew ? '添加信用卡' : '编辑信用卡')),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
          children: [
            const FieldLabel('昵称', required: true),
            AppTextField(controller: _nickname, hint: '例如：美国日常卡', validator: requiredText, autofillHints: const [AutofillHints.nickname]),
            const FieldLabel('完整卡号（可选，仅本机保存）'),
            AppTextField(
              controller: _number,
              hint: '列表默认掩码，详情可查看',
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9 ]'))],
              onChanged: _onNumberChanged,
            ),
            const FieldLabel('尾号', required: true),
            AppTextField(
              controller: _lastFour,
              hint: '后四位',
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(4)],
              validator: (v) => (v == null || v.trim().length < 3) ? '请填写尾号' : null,
            ),
            const FieldLabel('卡组织'),
            DropdownButtonFormField<CardBrand>(
              // ignore: deprecated_member_use
              value: _brand,
              items: [for (final b in CardBrand.values) DropdownMenuItem(value: b, child: Text(b.label))],
              onChanged: (v) => setState(() => _brand = v ?? CardBrand.other),
            ),
            const FieldLabel('卡面到期（仅备注，不走续费）'),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<int?>(
                    // ignore: deprecated_member_use
                    value: _month,
                    hint: const Text('月'),
                    items: [
                      const DropdownMenuItem(value: null, child: Text('月')),
                      for (var m = 1; m <= 12; m++) DropdownMenuItem(value: m, child: Text('$m 月')),
                    ],
                    onChanged: (v) => setState(() => _month = v),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: DropdownButtonFormField<int?>(
                    // ignore: deprecated_member_use
                    value: _year,
                    hint: const Text('年'),
                    items: [
                      const DropdownMenuItem(value: null, child: Text('年')),
                      for (var y = now.year - 1; y <= now.year + 15; y++)
                        DropdownMenuItem(value: y, child: Text('$y')),
                    ],
                    onChanged: (v) => setState(() => _year = v),
                  ),
                ),
              ],
            ),
            const FieldLabel('备注'),
            AppTextField(controller: _notes, maxLines: 3, hint: '可选'),
            const SizedBox(height: 24),
            FilledButton(onPressed: _save, child: const Text('保存')),
          ],
        ),
      ),
    );
  }
}
