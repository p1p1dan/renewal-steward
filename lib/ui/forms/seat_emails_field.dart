import 'package:material_ui/material_ui.dart';

import '../../core/seats.dart';
import 'common_fields.dart';

/// 席位邮箱编辑器：格子数量跟随席位数；全部选填。
class SeatEmailsField extends StatefulWidget {
  const SeatEmailsField({
    super.key,
    required this.seatCount,
    required this.emails,
    required this.onChanged,
    this.onTruncateNeeded,
  });

  final int seatCount;
  final List<String> emails;
  final ValueChanged<List<String>> onChanged;

  /// 当减少席位会丢掉已填邮箱时调用；返回 false 则不要截断（由父级恢复席位数）。
  final Future<bool> Function(int dropped)? onTruncateNeeded;

  @override
  State<SeatEmailsField> createState() => _SeatEmailsFieldState();
}

class _SeatEmailsFieldState extends State<SeatEmailsField> {
  late List<TextEditingController> _ctrls;
  var _alignBusy = false;

  @override
  void initState() {
    super.initState();
    _ctrls = _make(alignSeatEmailSlots(widget.seatCount, widget.emails));
  }

  @override
  void didUpdateWidget(covariant SeatEmailsField old) {
    super.didUpdateWidget(old);
    if (old.seatCount != widget.seatCount) {
      _realign(widget.seatCount);
    }
  }

  List<TextEditingController> _make(List<String> values) {
    return [for (final v in values) TextEditingController(text: v)];
  }

  List<String> _current() => [for (final c in _ctrls) c.text];

  Future<void> _realign(int nextCount) async {
    if (_alignBusy) return;
    _alignBusy = true;
    try {
      final current = _current();
      if (reducingWouldDropEmails(nextCount, current)) {
        final dropped = droppedFilledCount(nextCount, current);
        final ok = widget.onTruncateNeeded == null
            ? true
            : await widget.onTruncateNeeded!(dropped);
        if (!ok) return;
      }
      final next = alignSeatEmailSlots(nextCount, current);
      for (final c in _ctrls) {
        c.dispose();
      }
      setState(() => _ctrls = _make(next));
      widget.onChanged(normalizeSeatEmails(nextCount, next));
    } finally {
      _alignBusy = false;
    }
  }

  void _emit() {
    widget.onChanged(normalizeSeatEmails(widget.seatCount, _current()));
  }

  @override
  void dispose() {
    for (final c in _ctrls) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final filled = filledSeatCount(_current());
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const FieldLabel('席位邮箱（选填）'),
        Text(
          '每个席位可填一个邮箱，全部不是必填。已填 $filled / ${widget.seatCount}。',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: 8),
        for (var i = 0; i < _ctrls.length; i++) ...[
          AppTextField(
            controller: _ctrls[i],
            hint: '席位 ${i + 1} 的邮箱（可留空）',
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            onChanged: (_) => _emit(),
          ),
          if (i != _ctrls.length - 1) const SizedBox(height: 8),
        ],
      ],
    );
  }
}
