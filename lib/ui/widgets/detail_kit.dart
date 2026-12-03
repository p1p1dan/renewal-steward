import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import 'confirm.dart';

class KvRow extends StatelessWidget {
  const KvRow(this.label, this.value, {super.key, this.onTap});

  final String label;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final child = Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 108,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value.isEmpty ? '—' : value,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: onTap == null
                    ? null
                    : Theme.of(context).colorScheme.primary,
                fontWeight: onTap == null ? FontWeight.w500 : FontWeight.w600,
              ),
            ),
          ),
          if (onTap != null) const Icon(Icons.chevron_right, size: 18),
        ],
      ),
    );
    if (onTap == null) return child;
    return InkWell(onTap: onTap, child: child);
  }
}

class DetailCard extends StatelessWidget {
  const DetailCard({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        child: Column(
          children: [
            for (var i = 0; i < children.length; i++) ...[
              children[i],
              if (i < children.length - 1) const Divider(),
            ],
          ],
        ),
      ),
    );
  }
}

Future<void> openExternalUrl(BuildContext context, String? raw) async {
  if (raw == null || raw.trim().isEmpty) return;
  var text = raw.trim();
  if (!text.startsWith('http://') && !text.startsWith('https://')) {
    text = 'https://$text';
  }
  final uri = Uri.tryParse(text);
  if (uri == null) {
    showToast(context, '地址无效');
    return;
  }
  final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
  if (!ok && context.mounted) showToast(context, '无法打开链接');
}

class MissingPage extends StatelessWidget {
  const MissingPage({super.key, this.title = '找不到这条记录'});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('续费管家')),
      body: Center(child: Text(title)),
    );
  }
}

class AsyncBody extends StatelessWidget {
  const AsyncBody({
    super.key,
    required this.loading,
    required this.error,
    required this.child,
  });

  final bool loading;
  final Object? error;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (error != null) {
      return Center(child: Text('加载失败：$error'));
    }
    return child;
  }
}
