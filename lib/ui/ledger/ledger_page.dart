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
  bool? _estimate;

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(snapshotProvider);
    final settings = ref.watch(settingsProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('流水'),
        actions: [
          TextButton(
            onPressed: () => context.push('/ledger/new'),
            child: const Text('记一笔'),
          ),
        ],
      ),
      body: async.when(
        loading: () => const ListPlaceholder(),
        error: (e, _) => Center(child: Text('加载失败：$e')),
        data: (data) =>
            _body(context, data, settings.displayCurrency, settings.fxTable),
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

  Widget _body(
    BuildContext context,
    InventorySnapshot data,
    MoneyCurrency display,
    FxTable fx,
  ) {
    final colors = AppColors.of(context);
    final now = today();
    final monthSummary = summarizeLedger(
      data.ledger,
      rangeStart: monthStart(now),
      rangeEnd: monthEnd(now),
    );
    final yearSummary = summarizeLedger(
      data.ledger,
      rangeStart: yearStart(now),
      rangeEnd: yearEnd(now),
    );
    final monthTotals = convertLedgerTotals(
      income: monthSummary.income,
      expense: monthSummary.expense,
      display: display,
      fx: fx,
    );
    final yearTotals = convertLedgerTotals(
      income: yearSummary.income,
      expense: yearSummary.expense,
      display: display,
      fx: fx,
    );
    final annualized = fx.convertMap(
      SpendEstimate.fromBillables(collectBillables(data)).annualized,
      display,
    );
    final bounds = _bounds();
    var entries = [...data.ledger];
    entries = entries.where((e) {
      final date = parseIsoDate(e.date);
      if (date == null) return false;
      if (bounds.$1 != null && date.isBefore(dateOnly(bounds.$1!))) {
        return false;
      }
      if (bounds.$2 != null && date.isAfter(dateOnly(bounds.$2!))) return false;
      if (_type != null && e.type != _type!.name) return false;
      if (_cadence != null && LedgerCadence.fromName(e.cadence) != _cadence) {
        return false;
      }
      if (_category != null && e.category != _category) return false;
      if (_linkedType != null && e.linkedType != _linkedType!.name) {
        return false;
      }
      if (_estimate != null && e.isEstimate != _estimate) return false;
      return true;
    }).toList();

    final cats = [
      ...{for (final c in data.categories.where((c) => !c.isDisabled)) c.name},
      ...{
        for (final e in data.ledger)
          if (e.category.isNotEmpty) e.category,
      },
    ];
    final catList = cats.toSet().toList()..sort();
    final filtered = summarizeLedger(entries);
    final filteredTotals = convertLedgerTotals(
      income: filtered.income,
      expense: filtered.expense,
      display: display,
      fx: fx,
    );

    Widget chip(String label, bool selected, VoidCallback onTap) {
      return Padding(
        padding: const EdgeInsets.only(right: 8, bottom: 8),
        child: FilterChip(
          label: Text(label),
          selected: selected,
          onSelected: (_) => onTap(),
        ),
      );
    }

    final wide = MediaQuery.sizeOf(context).width >= kMediumBreakpoint;
    return ListView(
      padding: EdgeInsets.fromLTRB(wide ? 28 : 16, 12, wide ? 28 : 16, 40),
      children: [
        _LedgerSummary(
          display: display,
          month: monthTotals,
          year: yearTotals,
          annualized: annualized,
          estimateCount: monthSummary.estimateCount,
        ),
        const SizedBox(height: 18),
        Card(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _FilterGroup(
                  label: '时间',
                  children: [
                    chip(
                      '本月',
                      _range == _TimeRange.month,
                      () => setState(() => _range = _TimeRange.month),
                    ),
                    chip(
                      '本年',
                      _range == _TimeRange.year,
                      () => setState(() => _range = _TimeRange.year),
                    ),
                    chip('自定义', _range == _TimeRange.custom, () async {
                      final start = await showDatePicker(
                        context: context,
                        initialDate: _customStart ?? monthStart(today()),
                        firstDate: DateTime(2018),
                        lastDate: DateTime(2100),
                      );
                      if (start == null || !context.mounted) return;
                      final end = await showDatePicker(
                        context: context,
                        initialDate: _customEnd ?? today(),
                        firstDate: start,
                        lastDate: DateTime(2100),
                      );
                      if (end == null) return;
                      setState(() {
                        _range = _TimeRange.custom;
                        _customStart = dateOnly(start);
                        _customEnd = dateOnly(end);
                      });
                    }),
                  ],
                ),
                _FilterGroup(
                  label: '方向',
                  children: [
                    chip(
                      '全部方向',
                      _type == null,
                      () => setState(() => _type = null),
                    ),
                    chip(
                      '支出',
                      _type == LedgerType.expense,
                      () => setState(() => _type = LedgerType.expense),
                    ),
                    chip(
                      '收入',
                      _type == LedgerType.income,
                      () => setState(() => _type = LedgerType.income),
                    ),
                  ],
                ),
                _FilterGroup(
                  label: '周期',
                  children: [
                    chip(
                      '全部周期',
                      _cadence == null,
                      () => setState(() => _cadence = null),
                    ),
                    chip(
                      '周期性',
                      _cadence == LedgerCadence.recurring,
                      () => setState(() => _cadence = LedgerCadence.recurring),
                    ),
                    chip(
                      '按笔',
                      _cadence == LedgerCadence.oneOff,
                      () => setState(() => _cadence = LedgerCadence.oneOff),
                    ),
                  ],
                ),
                _FilterGroup(
                  label: '分类',
                  children: [
                    chip(
                      '全部分类',
                      _category == null,
                      () => setState(() => _category = null),
                    ),
                    for (final c in catList.take(12))
                      chip(
                        c,
                        _category == c,
                        () => setState(() => _category = c),
                      ),
                    Padding(
                      padding: const EdgeInsets.only(right: 8, bottom: 8),
                      child: ActionChip(
                        label: const Text('管理分类'),
                        onPressed: () => context.push('/ledger/categories'),
                      ),
                    ),
                  ],
                ),
                _FilterGroup(
                  label: '账性',
                  children: [
                    chip(
                      '全部账性',
                      _estimate == null,
                      () => setState(() => _estimate = null),
                    ),
                    chip(
                      '正账',
                      _estimate == false,
                      () => setState(() => _estimate = false),
                    ),
                    chip(
                      '估算',
                      _estimate == true,
                      () => setState(() => _estimate = true),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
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
          if (_range != _TimeRange.month ||
              _type != null ||
              _cadence != null ||
              _category != null ||
              _estimate != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                '筛选合计  支出 ${formatMoney(filteredTotals.expense, display)}  收入 ${formatMoney(filteredTotals.income, display)}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: colors.muted,
                  fontFeatures: kTabularFigures,
                ),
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
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(top: 18, bottom: 10),
            child: Text(label, style: Theme.of(context).textTheme.titleSmall),
          ),
        );
      }
      widgets.add(_LedgerRow(entry: e, data: data, display: display, fx: fx));
    }
    return widgets;
  }
}

class _LedgerSummary extends StatelessWidget {
  const _LedgerSummary({
    required this.display,
    required this.month,
    required this.year,
    required this.annualized,
    required this.estimateCount,
  });

  final MoneyCurrency display;
  final ConvertedTotals month;
  final ConvertedTotals year;
  final double annualized;
  final int estimateCount;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '本月',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                Text(
                  '展示币种：${currencyNoun(display)}',
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: colors.muted),
                ),
              ],
            ),
            const SizedBox(height: 22),
            Row(
              children: [
                Expanded(
                  child: _LedgerMetric(
                    label: '支出',
                    value: month.expense,
                    display: display,
                  ),
                ),
                Expanded(
                  child: _LedgerMetric(
                    label: '收入',
                    value: month.income,
                    display: display,
                  ),
                ),
                Expanded(
                  child: _LedgerMetric(
                    label: '结余',
                    value: month.profit,
                    display: display,
                    signed: true,
                    color: month.profit < 0 ? colors.overdue : colors.ink,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Divider(color: colors.divider),
            const SizedBox(height: 14),
            Wrap(
              spacing: 20,
              runSpacing: 8,
              children: [
                Text(
                  '本年  支出 ${formatMoney(year.expense, display)}  收入 ${formatMoney(year.income, display)}  结余 ${year.profit == 0 ? '' : (year.profit > 0 ? '+' : '-')}${formatMoney(year.profit.abs(), display)}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colors.muted,
                    fontFeatures: kTabularFigures,
                  ),
                ),
                Text(
                  '资源年化（估算）  ${formatMoney(annualized, display)}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colors.muted,
                    fontFeatures: kTabularFigures,
                  ),
                ),
                Text(
                  estimateCount == 0 ? '估算未计入结余' : '$estimateCount 笔估算未计入结余',
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: colors.muted),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _LedgerMetric extends StatelessWidget {
  const _LedgerMetric({
    required this.label,
    required this.value,
    required this.display,
    this.signed = false,
    this.color,
  });

  final String label;
  final double value;
  final MoneyCurrency display;
  final bool signed;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final amount = formatMoney(value.abs(), display);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: AppColors.of(context).muted),
        ),
        const SizedBox(height: 6),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            signed && value != 0 ? '${value > 0 ? '+' : '-'}$amount' : amount,
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(color: color, fontFeatures: kTabularFigures),
          ),
        ),
      ],
    );
  }
}

class _FilterGroup extends StatelessWidget {
  const _FilterGroup({required this.label, required this.children});

  final String label;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 2, bottom: 6),
            child: Text(
              label,
              style: Theme.of(context).textTheme.labelSmall
                  ?.copyWith(color: AppColors.of(context).muted),
            ),
          ),
          Wrap(children: children),
        ],
      ),
    );
  }
}

class _LedgerRow extends StatelessWidget {
  const _LedgerRow({
    required this.entry,
    required this.data,
    required this.display,
    required this.fx,
  });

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
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.push('/ledger/${entry.id}/edit'),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: isIncome ? colors.tint : colors.paper,
                    borderRadius: BorderRadius.circular(AppStyle.of(context).radiusMd),
                  ),
                  child: Icon(
                    isIncome
                        ? Icons.south_west_rounded
                        : Icons.north_east_rounded,
                    color: isIncome ? colors.ink : colors.muted,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: Theme.of(context).textTheme.titleSmall,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        [
                          LedgerType.fromName(entry.type).label,
                          cadence.label,
                          if (entry.category.isNotEmpty) entry.category,
                          if (entry.isEstimate) '估算',
                          ?linked,
                        ].join(' · '),
                        style: Theme.of(context).textTheme.bodySmall
                            ?.copyWith(color: colors.muted),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (original != display)
                        Text(
                          formatMoney(entry.amount, original),
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: colors.muted,
                                fontFeatures: kTabularFigures,
                              ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      '${isIncome ? '+' : '-'}${formatMoney(converted, display)}',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontFeatures: kTabularFigures,
                        color: entry.isEstimate
                            ? colors.muted
                            : (isIncome ? colors.ink : colors.body),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
