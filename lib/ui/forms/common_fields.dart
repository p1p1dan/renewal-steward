import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../core/dates.dart';
import '../../core/enums.dart';
import '../../core/money.dart';
import '../../theme/app_theme.dart';

class FieldLabel extends StatelessWidget {
  const FieldLabel(this.text, {super.key, this.required = false});

  final String text;
  final bool required;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6, top: 12),
      child: Row(
        children: [
          Text(text, style: Theme.of(context).textTheme.labelLarge),
          if (required)
            Text(' *', style: TextStyle(color: Theme.of(context).colorScheme.error, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.controller,
    this.hint,
    this.keyboardType,
    this.maxLines = 1,
    this.validator,
    this.inputFormatters,
    this.textInputAction,
    this.autofillHints,
    this.onChanged,
    this.prefix,
    this.enabled = true,
    this.obscureText = false,
    this.autocorrect = true,
    this.enableSuggestions = true,
  });

  final TextEditingController controller;
  final String? hint;
  final TextInputType? keyboardType;
  final int maxLines;
  final String? Function(String?)? validator;
  final List<TextInputFormatter>? inputFormatters;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final ValueChanged<String>? onChanged;
  final Widget? prefix;
  final bool enabled;
  final bool obscureText;
  final bool autocorrect;
  final bool enableSuggestions;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(hintText: hint, prefixIcon: prefix),
      keyboardType: keyboardType,
      maxLines: obscureText ? 1 : maxLines,
      obscureText: obscureText,
      autocorrect: autocorrect,
      enableSuggestions: enableSuggestions,
      validator: validator,
      inputFormatters: inputFormatters,
      textInputAction: textInputAction ?? TextInputAction.next,
      autofillHints: autofillHints,
      onChanged: onChanged,
      enabled: enabled,
    );
  }
}

class DatePickerField extends StatelessWidget {
  const DatePickerField({
    super.key,
    required this.value,
    required this.onChanged,
    this.hint = '选择日期',
    this.allowClear = true,
    this.validator,
  });

  final DateTime? value;
  final ValueChanged<DateTime?> onChanged;
  final String hint;
  final bool allowClear;
  final String? Function(DateTime?)? validator;

  @override
  Widget build(BuildContext context) {
    final label = value == null ? hint : DateFormat.yMMMd('zh_CN').format(value!);
    return FormField<DateTime>(
      initialValue: value,
      validator: validator,
      builder: (state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell(
              borderRadius: BorderRadius.circular(AppStyle.of(context).radiusMd),
              onTap: () async {
                final now = DateTime.now();
                final picked = await showDatePicker(
                  context: context,
                  locale: const Locale('zh', 'CN'),
                  initialDate: value ?? now,
                  firstDate: DateTime(now.year - 15),
                  lastDate: DateTime(now.year + 20),
                );
                if (picked != null) {
                  onChanged(dateOnly(picked));
                  state.didChange(dateOnly(picked));
                }
              },
              child: InputDecorator(
                decoration: InputDecoration(
                  hintText: hint,
                  suffixIcon: allowClear && value != null
                      ? IconButton(
                          tooltip: '清除',
                          icon: const Icon(Icons.close),
                          onPressed: () {
                            onChanged(null);
                            state.didChange(null);
                          },
                        )
                      : const Icon(Icons.calendar_today_outlined),
                  errorText: state.errorText,
                ),
                child: Text(
                  label,
                  style: TextStyle(
                    color: value == null
                        ? Theme.of(context).hintColor
                        : Theme.of(context).colorScheme.onSurface,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class CurrencyPicker extends StatelessWidget {
  const CurrencyPicker({super.key, required this.value, required this.onChanged});

  final MoneyCurrency value;
  final ValueChanged<MoneyCurrency> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<MoneyCurrency>(
      // ignore: deprecated_member_use
      value: value,
      items: [
        for (final c in sortCurrencies(MoneyCurrency.values))
          DropdownMenuItem(value: c, child: Text(c.label)),
      ],
      onChanged: (v) {
        if (v != null) onChanged(v);
      },
    );
  }
}

class CyclePicker extends StatelessWidget {
  const CyclePicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.allowNull = false,
  });

  final BillingCycle? value;
  final ValueChanged<BillingCycle?> onChanged;
  final bool allowNull;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<BillingCycle?>(
      // ignore: deprecated_member_use
      value: value,
      items: [
        if (allowNull) const DropdownMenuItem(value: null, child: Text('无（不记费用）')),
        for (final c in BillingCycle.values)
          DropdownMenuItem(value: c, child: Text(c.label)),
      ],
      onChanged: onChanged,
    );
  }
}

class MoneyField extends StatelessWidget {
  const MoneyField({
    super.key,
    required this.controller,
    this.validator,
    this.hint = '0',
  });

  final TextEditingController controller;
  final String? Function(String?)? validator;
  final String hint;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(hintText: hint),
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
      textInputAction: TextInputAction.next,
      validator: validator,
    );
  }
}

String? requiredText(String? v, {String message = '此项为必填'}) {
  if (v == null || v.trim().isEmpty) return message;
  return null;
}

double? optionalAmount(String raw) => parseMoney(raw);

class LinkPicker<T> extends StatelessWidget {
  const LinkPicker({
    super.key,
    required this.value,
    required this.items,
    required this.labelOf,
    required this.onChanged,
    this.hint = '不绑定',
    this.allowNone = true,
  });

  final T? value;
  final List<T> items;
  final String Function(T) labelOf;
  final ValueChanged<T?> onChanged;
  final String hint;
  final bool allowNone;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<T?>(
      // ignore: deprecated_member_use
      value: value,
      isExpanded: true,
      items: [
        if (allowNone) DropdownMenuItem<T?>(value: null, child: Text(hint)),
        for (final item in items)
          DropdownMenuItem<T?>(
            value: item,
            child: Text(labelOf(item), overflow: TextOverflow.ellipsis),
          ),
      ],
      onChanged: onChanged,
    );
  }
}
