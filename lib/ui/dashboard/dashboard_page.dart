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
      appBar: AppBar(title: const Text('总览'), actions: addTextAction(context)),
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
    final style = AppStyle.of(context);
    final attentionChrome = _attentionChrome(colors, style);

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= kMediumBreakpoint;
        final phone = constraints.maxWidth < kMediumBreakpoint;
        final twoColumn = constraints.maxWidth >= 700;
        final attention = SummaryCard(
          color: attentionChrome.fill,
          gradient: attentionChrome.gradient,
          radius: phone && style.skin == AppSkin.editorial
              ? BorderRadius.only(
                  topLeft: Radius.circular(style.radiusMd),
                  topRight: Radius.circular(style.radiusLg),
                  bottomLeft: Radius.circular(style.radiusMd),
                  bottomRight: Radius.circular(style.radiusMd),
                )
              : attentionChrome.radius,
          shadows: attentionChrome.shadows,
          borderColor: attentionChrome.border,
          onTap: () => context.push('/todos'),
          padding: phone
              ? const EdgeInsets.fromLTRB(14, 12, 14, 12)
              : const EdgeInsets.all(24),
          child: _AttentionCard(
            overdue: overdue,
            soon: soon,
            chrome: attentionChrome,
            dense: phone,
          ),
        );
        final kpi = SummaryCard(
          onTap: () => context.go('/ledger'),
          padding: phone
              ? const EdgeInsets.fromLTRB(14, 12, 14, 10)
              : const EdgeInsets.all(24),
          topAccent: style.skin == AppSkin.editorial ? colors.ink : null,
          shadows: switch (style.skin) {
            AppSkin.sticker => const [BoxShadow(color: Color(0xFFD7C4F5), offset: Offset(5, 6))],
            AppSkin.glass => [
              BoxShadow(color: colors.ink.withValues(alpha: 0.08), blurRadius: 24, offset: const Offset(0, 12)),
            ],
            _ => null,
          },
          child: _MonthKpi(
            display: display,
            expense: totals.expense,
            income: totals.income,
            balance: totals.profit,
            estimateCount: summary.estimateCount,
            dense: phone,
          ),
        );

        return ListView(
          padding: EdgeInsets.fromLTRB(wide ? 28 : 16, 12, wide ? 28 : 16, 40),
          children: [
            Text(
              '续费与收支，尽在掌握。',
              style: phone
                  ? Theme.of(context).textTheme.titleLarge
                  : Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 4),
            Text(
              '${now.year} 年 ${now.month} 月 ${now.day} 日 · 查看近期续费与本月收支',
              style: (phone
                      ? Theme.of(context).textTheme.bodySmall
                      : Theme.of(context).textTheme.bodyMedium)
                  ?.copyWith(color: colors.muted),
            ),
            SizedBox(height: phone ? 12 : 24),
            if (twoColumn)
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(flex: 6, child: attention),
                    const SizedBox(width: 16),
                    Expanded(flex: 5, child: kpi),
                  ],
                ),
              )
            else ...[
              attention,
              const SizedBox(height: 8),
              kpi,
            ],
            SizedBox(height: phone ? 16 : 30),
            Text('帐盘入口', style: Theme.of(context).textTheme.titleLarge),
            SizedBox(height: phone ? 8 : 14),
            _InventoryGrid(
              wide: wide,
              items: [
                _Inv(
                  '团队',
                  data.managedTeams.length,
                  '/teams',
                  Icons.groups_outlined,
                ),
                _Inv(
                  '服务器',
                  data.servers.length,
                  '/servers',
                  Icons.dns_outlined,
                ),
                _Inv(
                  '域名',
                  data.domains.length,
                  '/domains',
                  Icons.language_outlined,
                ),
                _Inv('静态 IP', data.ips.length, '/ips', Icons.router_outlined),
                _Inv(
                  '订阅',
                  data.subscriptions.length,
                  '/subscriptions',
                  Icons.subscriptions_outlined,
                ),
                _Inv(
                  '信用卡',
                  data.cards.length,
                  '/cards',
                  Icons.credit_card_outlined,
                ),
              ],
            ),
            SizedBox(height: phone ? 14 : 30),
            Row(
              children: [
                Expanded(
                  child: Text(
                    '待办',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                if (todos.isNotEmpty)
                  TextButton(
                    onPressed: () => context.push('/todos'),
                    child: const Text('查看全部待办'),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            if (todos.isEmpty)
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: phone ? 10 : 24,
                ),
                decoration: BoxDecoration(
                  color: colors.tint,
                  borderRadius: BorderRadius.circular(AppStyle.of(context).radiusLg),
                ),
                child: Row(
                  children: [
                    Icon(Icons.check_circle_outline_rounded, color: colors.ink),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        '最近没有即将到期的项目。',
                        style: Theme.of(context).textTheme.bodyMedium
                            ?.copyWith(color: colors.body),
                      ),
                    ),
                  ],
                ),
              )
            else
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
          ],
        );
      },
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

class _AttentionChrome {
  const _AttentionChrome({
    required this.foreground,
    required this.emphasis,
    this.fill,
    this.gradient,
    this.radius,
    this.shadows,
    this.border,
  });

  final Color foreground;
  final Color emphasis;
  final Color? fill;
  final Gradient? gradient;
  final BorderRadius? radius;
  final List<BoxShadow>? shadows;
  final Color? border;
}

_AttentionChrome _attentionChrome(AppColors colors, AppStyle style) {
  final radius = BorderRadius.circular(style.radiusLg);
  return switch (style.skin) {
    AppSkin.editorial => _AttentionChrome(
      fill: colors.deep,
      radius: BorderRadius.only(
        topLeft: Radius.circular(style.radiusMd),
        topRight: const Radius.circular(70),
        bottomLeft: Radius.circular(style.radiusMd),
        bottomRight: Radius.circular(style.radiusMd),
      ),
      border: colors.deep,
      foreground: colors.onDeep,
      emphasis: const Color(0xFFE6C56E),
    ),
    AppSkin.console => _AttentionChrome(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [colors.tint, colors.surfaceRaised],
      ),
      radius: radius,
      border: colors.ink.withValues(alpha: 0.45),
      foreground: colors.body,
      emphasis: colors.overdue,
    ),
    AppSkin.swiss => _AttentionChrome(
      fill: colors.deep,
      radius: BorderRadius.zero,
      border: colors.divider,
      foreground: colors.onDeep,
      emphasis: colors.signal,
    ),
    AppSkin.glass => _AttentionChrome(
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF6D5CE7), Color(0xFF5B7CFA)],
      ),
      radius: radius,
      border: const Color(0x73FFFFFF),
      shadows: const [BoxShadow(color: Color(0x476D5CE7), blurRadius: 28, offset: Offset(0, 16))],
      foreground: const Color(0xFFFFFFFF),
      emphasis: const Color(0xFFFFFFFF),
    ),
    AppSkin.sticker => _AttentionChrome(
      fill: colors.surfaceRaised,
      radius: radius,
      border: colors.divider,
      shadows: [BoxShadow(color: colors.signal.withValues(alpha: 0.72), offset: const Offset(5, 6))],
      foreground: colors.body,
      emphasis: colors.overdue,
    ),
  };
}

class _AttentionCard extends StatelessWidget {
  const _AttentionCard({
    required this.overdue,
    required this.soon,
    required this.chrome,
    required this.dense,
  });

  final int overdue;
  final int soon;
  final _AttentionChrome chrome;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final style = AppStyle.of(context);
    final count = overdue > 0 ? overdue : (soon > 0 ? soon : null);
    final titleRest = overdue > 0
        ? ' 项已逾期'
        : (soon > 0 ? ' 项即将到期' : '近期无需处理');
    final subtitle = overdue > 0 && soon > 0
        ? '$soon 项将在 14 天内到期'
        : (overdue > 0
              ? '优先处理这些项目，避免服务中断'
              : (soon > 0 ? '未来 14 天需要留意' : '最近没有即将到期的项目。'));

    final titleStyle = (dense
            ? Theme.of(context).textTheme.titleLarge
            : Theme.of(context).textTheme.headlineMedium)
        ?.copyWith(color: chrome.foreground);
    final title = Text.rich(
      TextSpan(
        children: [
          if (count != null)
            TextSpan(
              text: '$count',
              style: TextStyle(color: chrome.emphasis),
            ),
          TextSpan(text: titleRest),
        ],
      ),
      style: titleStyle,
    );
    final detail = Text(
      subtitle,
      style: (dense
              ? Theme.of(context).textTheme.bodySmall
              : Theme.of(context).textTheme.bodyMedium)
          ?.copyWith(color: chrome.foreground.withValues(alpha: 0.66)),
    );
    final action = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '查看全部待办',
          style: Theme.of(context).textTheme.labelLarge?.copyWith(color: chrome.foreground),
        ),
        const SizedBox(width: 4),
        Icon(Icons.arrow_forward_rounded, color: chrome.foreground, size: 16),
      ],
    );
    if (dense) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                style.sticker
                    ? Icons.sentiment_satisfied_alt_rounded
                    : Icons.notifications_none_rounded,
                color: chrome.foreground.withValues(alpha: 0.78),
                size: 16,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '需要留意',
                  style: Theme.of(context).textTheme.labelLarge
                      ?.copyWith(color: chrome.foreground.withValues(alpha: 0.78)),
                ),
              ),
              action,
            ],
          ),
          const SizedBox(height: 6),
          title,
          const SizedBox(height: 2),
          detail,
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              style.sticker
                  ? Icons.sentiment_satisfied_alt_rounded
                  : Icons.notifications_none_rounded,
              color: chrome.foreground.withValues(alpha: 0.78),
              size: 20,
            ),
            const SizedBox(width: 8),
            Text(
              '需要留意',
              style: Theme.of(context).textTheme.labelLarge
                  ?.copyWith(color: chrome.foreground.withValues(alpha: 0.78)),
            ),
          ],
        ),
        const SizedBox(height: 22),
        title,
        const SizedBox(height: 8),
        detail,
        const SizedBox(height: 22),
        action,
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
    required this.dense,
  });

  final MoneyCurrency display;
  final double expense;
  final double income;
  final double balance;
  final int estimateCount;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final estimate = Text(
      estimateCount == 0 ? '估算未计入结余' : '$estimateCount 笔估算未计入结余',
      style: Theme.of(context).textTheme.bodySmall?.copyWith(color: colors.muted),
    );
    if (dense) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '本月（${currencyNoun(display)}）',
            style: Theme.of(context).textTheme.labelLarge,
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _KpiCell(
                  label: '支出',
                  amount: expense,
                  display: display,
                  dense: true,
                ),
              ),
              Expanded(
                child: _KpiCell(
                  label: '收入',
                  amount: income,
                  display: display,
                  dense: true,
                ),
              ),
              Expanded(
                child: _KpiCell(
                  label: '结余',
                  amount: balance,
                  display: display,
                  signed: true,
                  dense: true,
                  color: balance < 0 ? colors.overdue : colors.ink,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          estimate,
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                '本月（${currencyNoun(display)}）',
                style: Theme.of(context).textTheme.labelLarge,
              ),
            ),
            Icon(Icons.receipt_long_outlined, color: colors.muted, size: 20),
          ],
        ),
        const SizedBox(height: 18),
        Text(
          '支出',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: colors.muted),
        ),
        const SizedBox(height: 4),
        Text(
          formatMoney(expense, display),
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontFeatures: kTabularFigures),
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(child: _KpiCell(label: '收入', amount: income, display: display)),
            Expanded(
              child: _KpiCell(
                label: '结余',
                amount: balance,
                display: display,
                signed: true,
                color: balance < 0 ? colors.overdue : colors.ink,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        estimate,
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
    this.dense = false,
    this.color,
  });

  final String label;
  final double amount;
  final MoneyCurrency display;
  final bool signed;
  final bool dense;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final text = formatMoney(amount.abs(), display);
    final shown = signed
        ? (amount > 0 ? '+$text' : (amount < 0 ? '-$text' : text))
        : text;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: AppColors.of(context).muted),
        ),
        const SizedBox(height: 2),
        Text(
          shown,
          style: (dense
                  ? Theme.of(context).textTheme.titleSmall
                  : Theme.of(context).textTheme.titleMedium)
              ?.copyWith(color: color, fontFeatures: kTabularFigures),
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
    final style = AppStyle.of(context);
    const stickerShadow = <Color>[Color(0xFFB7E3C4), Color(0xFFD7C4F5), Color(0xFFF5A9A2)];
    final gap = style.skin == AppSkin.swiss ? 0.0 : (wide ? 12.0 : 8.0);
    final iconBox = wide ? 38.0 : 28.0;
    return GridView.count(
      crossAxisCount: wide ? 3 : 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: wide ? 2.7 : 2.85,
      mainAxisSpacing: gap,
      crossAxisSpacing: gap,
      children: [
        for (var i = 0; i < items.length; i++)
          DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(style.radiusLg),
              boxShadow: style.sticker
                  ? [BoxShadow(color: stickerShadow[i % stickerShadow.length], offset: const Offset(3, 4))]
                  : null,
            ),
            child: Card(
              elevation: style.sticker ? 0 : null,
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => context.push(items[i].path),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: wide ? 14 : 10, vertical: wide ? 12 : 0),
                  child: Row(
                    children: [
                      Container(
                        width: iconBox,
                        height: iconBox,
                        decoration: BoxDecoration(
                          color: colors.tint,
                          borderRadius: BorderRadius.circular(style.radiusSm),
                          border: style.sticker
                              ? Border.all(color: colors.divider, width: style.borderWidth)
                              : null,
                        ),
                        child: Icon(items[i].icon, color: colors.ink, size: wide ? 21 : 16),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          items[i].label,
                          style: Theme.of(context).textTheme.labelLarge,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '${items[i].count}',
                        style: (wide
                                ? Theme.of(context).textTheme.titleLarge
                                : Theme.of(context).textTheme.titleMedium)
                            ?.copyWith(fontFeatures: kTabularFigures),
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
