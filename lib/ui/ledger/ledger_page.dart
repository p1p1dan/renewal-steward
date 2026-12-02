import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/dates.dart';
import '../../core/enums.dart';
import '../../core/expiry.dart';
import '../../core/fx.dart';
import '../../core/money.dart';
import '../../data/app_database.dart';
import '../../data/repository.dart';
import '../../providers.dart';
import '../../theme/app_theme.dart';
import '../dashboard/dashboard_page.dart';
import '../widgets/empty_state.dart';
import '../widgets/placeholders.dart';

class LedgerPage extends ConsumerStatefulWidget {
  const LedgerPage({super.key});
  @override
  ConsumerState<LedgerPage> createState() => _LedgerPageState();
}

enum _TimeRange { month, year, custom }

class _LedgerPageState extends ConsumerState<LedgerPage> {
  _TimeRange _range = _TimeRange.month;
  DateTime? _customStart;
  DateTime? _customEnd;
  LedgerType? _type;
  LedgerCadence? _cadence;
  String? _category;
  ResourceType? _linkedType;
  bool? _estimate; // null = all, false = official, true = estimate

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(snapshotProvider);
    final settings = ref.watch(settingsProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('流水'),
        actions: [
          TextButton(onPressed: () => context.push('/ledger/new'), child: const Text('记一笔')),
        ],
      ),
      body: async.when(
        loading: () => const ListPlaceholder(),
        error: (e, _) => Center(child: Text('加载失败：$e')),
        data: (data) => _body(context, data, settings.displayCurrency, settings.fxTable),
      ),
    );
  }

  (DateTime?, DateTime?) _bounds() {
    final now = today();
    return switch (_range) {
      _TimeRange.month => (monthStart(now), monthEnd(now)),
      _TimeRange.year => (yearStart(now), yearEnd(now)),
      _TimeRange.custom => (_customStart, _customEnd),
    };
  }

  Widget _body(BuildContext context, InventorySnapshot data, MoneyCurrency display, FxTable fx) {
    final colors = AppColors.of(context);
    final now = today();
    final monthSummary = summarizeLedger(data.ledger, rangeStart: monthStart(now), rangeEnd: monthEnd(now));
    final yearSummary = summarizeLedger(data.ledger, rangeStart: yearStart(now), rangeEnd: yearEnd(now));
    final monthTotals = convertLedgerTotals(income: monthSummary.income, expense: monthSummary.expense, display: display, fx: fx);
    final yearTotals = convertLedgerTotals(income: yearSummary.income, expense: yearSummary.expense, display: display, fx: fx);
    final annualized = fx.convertMap(SpendEstimate.fromBillables(collectBillables(data)).annualized, display);

    final bounds = _bounds();
    var entries = [...data.ledger];
    entries = entries.where((e) {
      final date = parseIsoDate(e.date);
      if (date == null) return false;
      if (bounds.$1 != null && date.isBefore(dateOnly(bounds.$1!))) return false;
      if (bounds.$2 != null && date.isAfter(dateOnly(bounds.$2!))) return false;
      if (_type != null && e.type != _type!.name) return false;
      if (_cadence != null && LedgerCadence.fromName(e.cadence) != _cadence) return false;
      if (_category != null && e.category != _category) return false;
      if (_linkedType != null && e.linkedType != _linkedType!.name) return false;
      if (_estimate != null && e.isEstimate != _estimate) return false;
      return true;
    }).toList();

    final cats = [
      ...{for (final c in data.categories.where((c) => !c.isDisabled)) c.name},
      ...{for (final e in data.ledger) if (e.category.isNotEmpty) e.category},
    ];
    final catList = cats.toSet().toList()..sort();

    final filtered = summarizeLedger(entries);
    final filteredTotals = convertLedgerTotals(income: filtered.income, expense: filtered.expense, display: display, fx: fx);

    Widget chip(String label, bool selected, VoidCallback onTap) {
      return Padding(
        padding: const EdgeInsets.only(right: 8, bottom: 8),
        child: FilterChip(label: Text(label), selected: selected, onSelected: (_) => onTap()),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: [
        Text('展示币种：${currencyNoun(display)}', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: colors.muted)),
        const SizedBox(height: 12),
        Text('本月', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        Text('支出  ${formatMoney(monthTotals.expense, display)}', style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontFeatures: kTabularFigures)),
        Text('收入  ${formatMoney(monthTotals.income, display)}', style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontFeatures: kTabularFigures)),
        Text(
          '结余  ${monthTotals.profit >= 0 ? '+' : '-'}${formatMoney(monthTotals.profit.abs(), display)}',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            fontFeatures: kTabularFigures,
            color: monthTotals.profit < 0 ? colors.overdue : null,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          monthSummary.estimateCount == 0 ? '估算未计入结余' : '${monthSummary.estimateCount} 笔估算未计入结余',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: colors.muted),
        ),
        const SizedBox(height: 10),
        Text(
          '本年  支出 ${formatMoney(yearTotals.expense, display)}  收入 ${formatMoney(yearTotals.income, display)}  结余 ${yearTotals.profit >= 0 ? '+' : '-'}${formatMoney(yearTotals.profit.abs(), display)}',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: colors.muted, fontFeatures: kTabularFigures),
        ),
        Text(
          '资源年化（估算）  ${formatMoney(annualized, display)}',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: colors.muted, fontFeatures: kTabularFigures),
        ),
        const SizedBox(height: 16),
        Wrap(children: [
          chip('本月', _range == _TimeRange.month, () => setState(() => _range = _TimeRange.month)),
          chip('本年', _range == _TimeRange.year, () => setState(() => _range = _TimeRange.year)),
          chip('自定义', _range == _TimeRange.custom, () async {
            final start = await showDatePicker(context: context, initialDate: _customStart ?? monthStart(today()), firstDate: DateTime(2018), lastDate: DateTime(2100));
            if (start == null || !context.mounted) return;
            final end = await showDatePicker(context: context, initialDate: _customEnd ?? today(), firstDate: start, lastDate: DateTime(2100));
            if (end == null) return;
            setState(() {
              _range = _TimeRange.custom;
              _customStart = dateOnly(start);
              _customEnd = dateOnly(end);
            });
          }),
        ]),
        Wrap(children: [
          chip('全部方向', _type == null, () => setState(() => _type = null)),
          chip('支出', _type == LedgerType.expense, () => setState(() => _type = LedgerType.expense)),
          chip('收入', _type == LedgerType.income, () => setState(() => _type = LedgerType.income)),
        ]),
        Wrap(children: [
          chip('全部周期', _cadence == null, () => setState(() => _cadence = null)),
          chip('周期性', _cadence == LedgerCadence.recurring, () => setState(() => _cadence = LedgerCadence.recurring)),
          chip('按笔', _cadence == LedgerCadence.oneOff, () => setState(() => _cadence = LedgerCadence.oneOff)),
        ]),
        Wrap(children: [
          chip('全部分类', _category == null, () => setState(() => _category = null)),
          for (final c in catList.take(12))
            chip(c, _category == c, () => setState(() => _category = c)),
          Padding(
            padding: const EdgeInsets.only(right: 8, bottom: 8),
            child: ActionChip(label: const Text('管理分类'), onPressed: () => context.push('/ledger/categories')),
          ),
        ]),
        Wrap(children: [
          chip('全部账性', _estimate == null, () => setState(() => _estimate = null)),
          chip('正账', _estimate == false, () => setState(() => _estimate = false)),
          chip('估算', _estimate == true, () => setState(() => _estimate = true)),
        ]),
        if (entries.isEmpty && data.ledger.isEmpty)
          EmptyState(
            icon: Icons.receipt_long_outlined,
            title: '还没有记录。可以记一笔收支',
            message: '',
            actionLabel: '记一笔',
            onAction: () => context.push('/ledger/new'),
          )
        else if (entries.isEmpty)
          EmptyState(
            icon: Icons.filter_alt_outlined,
            title: '这组筛选没有记录',
            message: '',
            actionLabel: '清除筛选',
            onAction: () => setState(() {
              _range = _TimeRange.month;
              _type = null;
              _cadence = null;
              _category = null;
              _linkedType = null;
              _estimate = null;
            }),
          )
        else ...[
          if (_range != _TimeRange.month || _type != null || _cadence != null || _category != null || _estimate != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                '筛选合计  支出 ${formatMoney(filteredTotals.expense, display)}  收入 ${formatMoney(filteredTotals.income, display)}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: colors.muted, fontFeatures: kTabularFigures),
              ),
            ),
          ..._grouped(context, entries, data, display, fx),
        ],
      ],
    );
  }

  List<Widget> _grouped(
    BuildContext context,
    List<LedgerEntry> entries,
    InventorySnapshot data,
    MoneyCurrency display,
    FxTable fx,
  ) {
    final widgets = <Widget>[];
    String? lastDate;
    for (final e in entries) {
      if (e.date != lastDate) {
        lastDate = e.date;
        final dt = parseIsoDate(e.date);
        final label = dt == null ? e.date : '${dt.month} 月 ${dt.day} 日';
        widgets.add(Padding(
          padding: const EdgeInsets.only(top: 16, bottom: 4),
          child: Text(label, style: Theme.of(context).textTheme.titleSmall),
        ));
      }
      widgets.add(_LedgerRow(entry: e, data: data, display: display, fx: fx));
    }
    return widgets;
  }
}

class _LedgerRow extends StatelessWidget {
  const _LedgerRow({required this.entry, required this.data, required this.display, required this.fx});

  final LedgerEntry entry;
  final InventorySnapshot data;
  final MoneyCurrency display;
  final FxTable fx;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final original = MoneyCurrency.fromCode(entry.currency);
    final converted = fx.convert(entry.amount, original, display);
    final isIncome = entry.type == LedgerType.income.name;
    final cadence = LedgerCadence.fromName(entry.cadence);
    String? linked;
    if (entry.linkedType != null && entry.linkedId != null) {
      final type = ResourceType.fromName(entry.linkedType);
      if (type != null) linked = data.labelOf(type, entry.linkedId!);
    }
    final title = entry.notes.trim().isNotEmpty
        ? entry.notes.trim()
        : (linked ?? (entry.category.isEmpty ? '未分类' : entry.category));
    return InkWell(
      onTap: () => context.push('/ledger/${entry.id}/edit'),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text(
                      [
                        LedgerType.fromName(entry.type).label,
                        cadence.label,
                        if (entry.category.isNotEmpty) entry.category,
                        if (entry.isEstimate) '估算',
                        if (linked != null) linked,
                      ].join('  '),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(color: colors.muted),
                    ),
                    if (original != display)
                      Text(
                        formatMoney(entry.amount, original),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(color: colors.muted, fontFeatures: kTabularFigures),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Text(
                '${isIncome ? '' : ''}${formatMoney(converted, display)}',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontFeatures: kTabularFigures,
                  color: entry.isEstimate ? colors.muted : (isIncome ? colors.ink : colors.body),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
