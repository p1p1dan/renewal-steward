import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/dates.dart';
import '../../core/enums.dart';
import '../../core/expiry.dart';
import '../../core/fx.dart';
import '../../core/money.dart';
import '../../data/repository.dart';
import '../../providers.dart';
import '../../theme/app_theme.dart';
import '../widgets/add_menu.dart';
import '../widgets/placeholders.dart';
import '../widgets/resource_card.dart';

String currencyNoun(MoneyCurrency c) => switch (c) {
  MoneyCurrency.cny => '人民币',
  MoneyCurrency.usd => '美元',
  MoneyCurrency.jpy => '日元',
  MoneyCurrency.cad => '加元',
};

class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snap = ref.watch(snapshotProvider);
    final settings = ref.watch(settingsProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('续费管家'),
        actions: addTextAction(context),
      ),
      body: snap.when(
        loading: () => const DashboardPlaceholder(),
        error: (e, _) => Center(child: Text('加载失败：$e')),
        data: (data) => _DashboardBody(
          data: data,
          display: settings.displayCurrency,
          fx: settings.fxTable,
        ),
      ),
    );
  }
}

class _DashboardBody extends StatelessWidget {
  const _DashboardBody({
    required this.data,
    required this.display,
    required this.fx,
  });

  final InventorySnapshot data;
  final MoneyCurrency display;
  final FxTable fx;

  @override
  Widget build(BuildContext context) {
    final todos = collectUpcoming(data, windowDays: 14);
    final overdue = todos.where((e) => daysUntil(e.expiry)! < 0).length;
    final soon = todos.length - overdue;
    final now = today();
    final summary = summarizeLedger(
      data.ledger,
      rangeStart: monthStart(now),
      rangeEnd: monthEnd(now),
    );
    final totals = convertLedgerTotals(
      income: summary.income,
      expense: summary.expense,
      display: display,
      fx: fx,
    );
    final colors = AppColors.of(context);
    final wide = MediaQuery.sizeOf(context).width >= kMediumBreakpoint;
    final attention = SummaryCard(
      onTap: () => context.push('/todos'),
      child: _AttentionCard(overdue: overdue, soon: soon),
    );
    final kpi = SummaryCard(
      onTap: () => context.go('/ledger'),
      child: _MonthKpi(
        display: display,
        expense: totals.expense,
        income: totals.income,
        balance: totals.profit,
        estimateCount: summary.estimateCount,
      ),
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: [
        if (wide)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: attention),
              const SizedBox(width: 12),
              Expanded(child: kpi),
            ],
          )
        else ...[
          attention,
          const SizedBox(height: 12),
          kpi,
        ],
        const SizedBox(height: 20),
        Text('帐盘入口', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        _InventoryGrid(
          wide: wide,
          items: [
            _Inv('团队', data.managedTeams.length, '/teams', Icons.groups_outlined),
            _Inv('服务器', data.servers.length, '/servers', Icons.dns_outlined),
            _Inv('域名', data.domains.length, '/domains', Icons.language_outlined),
            _Inv('静态 IP', data.ips.length, '/ips', Icons.router_outlined),
            _Inv('订阅', data.subscriptions.length, '/subscriptions', Icons.subscriptions_outlined),
            _Inv('信用卡', data.cards.length, '/cards', Icons.credit_card_outlined),
          ],
        ),
        const SizedBox(height: 20),
        Text('待办', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 4),
        if (todos.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(
              '最近没有即将到期的项目。',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: colors.muted),
            ),
          )
        else ...[
          AdaptiveResourceCollection(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            items: [
              for (final item in todos.take(wide ? 8 : 5))
                ResourceCardData(
                  title: item.title,
                  subtitle: item.subtitle,
                  expiry: item.expiry,
                  fee: item.fee,
                  currency: item.currency,
                  display: display,
                  fx: fx,
                  onTap: () => _open(context, item),
                ),
            ],
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: () => context.push('/todos'),
              child: const Text('查看全部待办'),
            ),
          ),
        ],
      ],
    );
  }

  void _open(BuildContext context, UpcomingItem item) {
    switch (item.type) {
      case ResourceType.domain:
        context.push('/domains/${item.id}');
      case ResourceType.staticIp:
        context.push('/ips/${item.id}');
      case ResourceType.server:
        context.push('/servers/${item.id}');
      case ResourceType.claudeTeam:
        context.push('/teams/${item.id}');
      case ResourceType.subscription:
        context.push('/subscriptions/${item.id}');
      case ResourceType.deployedApp:
        final app = data.appById(item.id);
        if (app != null) context.push('/servers/${app.serverId}');
      case ResourceType.creditCard:
        context.push('/cards/${item.id}');
    }
  }
}

class _AttentionCard extends StatelessWidget {
  const _AttentionCard({
    required this.overdue,
    required this.soon,
  });

  final int overdue;
  final int soon;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final String text;
    if (overdue == 0 && soon == 0) {
      text = '最近没有即将到期的项目。';
    } else if (overdue > 0 && soon > 0) {
      text = '有 $overdue 项已逾期，*暂存*';
    } else if (overdue > 0) {
      text = '有 $overdue 项已逾期。';
    } else {
      text = '有 $soon 项将在 14 天内到期。';
    }

    final lines = <InlineSpan>[];
    if (overdue > 0 && soon > 0) {
      lines.addAll([
        TextSpan(text: '有 $overdue 项已逾期。\n'),
        TextSpan(text: '$soon 项将在 14 天内到期。'),
      ]);
    } else {
      lines.add(TextSpan(text: text));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('需要留意', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 6),
        Text.rich(
          TextSpan(
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: overdue > 0
                  ? colors.overdue
                  : (soon > 0 ? colors.due : colors.body),
              fontWeight: FontWeight.w500,
            ),
            children: lines,
          ),
        ),
      ],
    );
  }
}

class _MonthKpi extends StatelessWidget {
  const _MonthKpi({
    required this.display,
    required this.expense,
    required this.income,
    required this.balance,
    required this.estimateCount,
  });

  final MoneyCurrency display;
  final double expense;
  final double income;
  final double balance;
  final int estimateCount;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '本月（${currencyNoun(display)}）',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _KpiCell(label: '支出', amount: expense, display: display)),
            Expanded(child: _KpiCell(label: '收入', amount: income, display: display)),
            Expanded(
              child: _KpiCell(
                label: '结余',
                amount: balance,
                display: display,
                signed: true,
                color: balance < 0 ? colors.overdue : null,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          estimateCount == 0 ? '估算未计入结余' : '$estimateCount 笔估算未计入结余',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: colors.muted),
        ),
      ],
    );
  }
}

class _KpiCell extends StatelessWidget {
  const _KpiCell({
    required this.label,
    required this.amount,
    required this.display,
    this.signed = false,
    this.color,
  });

  final String label;
  final double amount;
  final MoneyCurrency display;
  final bool signed;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final text = formatMoney(amount.abs(), display);
    final shown = signed ? (amount > 0 ? '+$text' : (amount < 0 ? '-$text' : text)) : text;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 4),
        Text(
          shown,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: color,
            fontFeatures: kTabularFigures,
          ),
        ),
      ],
    );
  }
}

class _Inv {
  const _Inv(this.label, this.count, this.path, this.icon);
  final String label;
  final int count;
  final String path;
  final IconData icon;
}

class _InventoryGrid extends StatelessWidget {
  const _InventoryGrid({required this.items, required this.wide});

  final List<_Inv> items;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final columns = wide ? 3 : 2;
    return GridView.count(
      crossAxisCount: columns,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: wide ? 2.6 : 2.2,
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      children: [
        for (final item in items)
          Card(
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => context.push(item.path),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 56),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  child: Row(
                    children: [
                      Icon(item.icon, color: colors.ink, size: 22),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(item.label, style: Theme.of(context).textTheme.bodyLarge),
                      ),
                      Text(
                        '${item.count}',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontFeatures: kTabularFigures,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
