import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../theme/app_theme.dart';

Future<void> showAddMenu(BuildContext context) async {
  final path = isWideLayout(context)
      ? await showDialog<String>(
          context: context,
          builder: (ctx) => const Dialog(
            child: SizedBox(width: 440, child: _AddMenuContent()),
          ),
        )
      : await showModalBottomSheet<String>(
          context: context,
          showDragHandle: true,
          isScrollControlled: true,
          builder: (ctx) => const _AddMenuContent(),
        );
  if (path != null && context.mounted) context.push(path);
}

class _AddMenuContent extends StatelessWidget {
  const _AddMenuContent();

  @override
  Widget build(BuildContext context) {
    final items = const [
      ('添加管理员账户', '/teams/new', Icons.groups_outlined),
      ('添加席位邮箱', '/seats/new', Icons.alternate_email_rounded),
      ('添加我加入的席位', '/joined/new', Icons.person_add_alt_outlined),
      ('添加服务器', '/servers/new', Icons.dns_outlined),
      ('添加域名', '/domains/new', Icons.language_outlined),
      ('添加静态 IP', '/ips/new', Icons.router_outlined),
      ('添加订阅', '/subscriptions/new', Icons.subscriptions_outlined),
      ('记一笔', '/ledger/new', Icons.receipt_long_outlined),
      ('添加信用卡', '/cards/new', Icons.credit_card_outlined),
    ];
    return SafeArea(
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
            child: Text('添加', style: Theme.of(context).textTheme.titleLarge),
          ),
          for (final item in items)
            ListTile(
              leading: Icon(item.$3),
              title: Text(item.$1),
              trailing: const Icon(Icons.chevron_right_rounded, size: 20),
              onTap: () => Navigator.pop(context, item.$2),
            ),
        ],
      ),
    );
  }
}

List<Widget> addTextAction(BuildContext context, {String label = '添加'}) {
  return [
    TextButton.icon(
      onPressed: () => showAddMenu(context),
      icon: const Icon(Icons.add, size: 20),
      label: Text(label),
    ),
  ];
}
