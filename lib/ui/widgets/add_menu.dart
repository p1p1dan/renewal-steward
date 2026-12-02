
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

Future<void> showAddMenu(BuildContext context) async {
  final path = await showModalBottomSheet<String>(
    context: context,
    showDragHandle: true,
    builder: (ctx) {
      Widget item(String label, String route) {
        return ListTile(
          title: Text(label),
          onTap: () => Navigator.pop(ctx, route),
          minVerticalPadding: 16,
        );
      }

      return SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
              child: Text('添加', style: Theme.of(ctx).textTheme.titleLarge),
            ),
            item('添加管理员账户', '/teams/new'),
            item('添加席位邮箱', '/seats/new'),
            item('添加我加入的席位', '/joined/new'),
            item('添加服务器', '/servers/new'),
            item('添加域名', '/domains/new'),
            item('添加静态 IP', '/ips/new'),
            item('添加订阅', '/subscriptions/new'),
            item('记一笔', '/ledger/new'),
            item('添加信用卡', '/cards/new'),
            const SizedBox(height: 8),
          ],
        ),
      );
    },
  );
  if (path != null && context.mounted) context.push(path);
}

List<Widget> addTextAction(BuildContext context, {String label = '添加'}) {
  return [
    TextButton(
      onPressed: () => showAddMenu(context),
      child: Text(label),
    ),
  ];
}
