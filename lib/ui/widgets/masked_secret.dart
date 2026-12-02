import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../core/card_mask.dart';
import 'confirm.dart';

class MaskedSecret extends StatefulWidget {
  const MaskedSecret({
    super.key,
    required this.masked,
    this.revealed,
    this.label = '卡号',
    this.groupAsCard = true,
  });

  final String masked;
  final String? revealed;
  final String label;
  /// 卡号显示时分组；密码等普通密钥按原文显示，复制时也不去掉非数字字符。
  final bool groupAsCard;

  @override
  State<MaskedSecret> createState() => _MaskedSecretState();
}

class _MaskedSecretState extends State<MaskedSecret> {
  var _open = false;

  @override
  Widget build(BuildContext context) {
    final canReveal = widget.revealed != null && widget.revealed!.isNotEmpty;
    final raw = widget.revealed ?? '';
    final text = _open && canReveal
        ? (widget.groupAsCard ? groupCardNumber(raw) : raw)
        : widget.masked;
    return Row(
      children: [
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(letterSpacing: widget.groupAsCard ? 0.6 : 0.2),
          ),
        ),
        if (canReveal)
          IconButton(
            tooltip: _open ? '隐藏' : (widget.groupAsCard ? '查看完整卡号' : '查看${widget.label}'),
            onPressed: () => setState(() => _open = !_open),
            icon: Icon(_open ? Icons.visibility_off_outlined : Icons.visibility_outlined),
          ),
        IconButton(
          tooltip: '复制',
          onPressed: () async {
            final value = _open && canReveal
                ? (widget.groupAsCard ? digitsOnly(raw) : raw)
                : widget.masked;
            await Clipboard.setData(ClipboardData(text: value));
            if (context.mounted) showToast(context, '已复制${widget.label}');
          },
          icon: const Icon(Icons.copy_outlined),
        ),
      ],
    );
  }
}
