import 'package:material_ui/material_ui.dart';

import '../../theme/app_theme.dart';

/// Login credentials, hidden by default. Re-hides when the page is left
/// or the app goes to the background.
class CredentialReveal extends StatefulWidget {
  const CredentialReveal({
    super.key,
    required this.username,
    required this.password,
  });

  final String username;
  final String password;

  @override
  State<CredentialReveal> createState() => _CredentialRevealState();
}

class _CredentialRevealState extends State<CredentialReveal> with WidgetsBindingObserver {
  var _open = false;

  bool get _hasCreds =>
      widget.username.trim().isNotEmpty || widget.password.isNotEmpty;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      if (_open && mounted) setState(() => _open = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    if (!_hasCreds) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 8),
        child: Text('未保存登录凭证'),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('登录凭证', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 6),
          if (!_open)
            Text(
              '已保存，点按显示',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: colors.muted),
            )
          else ...[
            Text('用户名', style: Theme.of(context).textTheme.labelMedium?.copyWith(color: colors.muted)),
            Text(
              widget.username.trim().isEmpty ? '—' : widget.username,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 8),
            Text('密码', style: Theme.of(context).textTheme.labelMedium?.copyWith(color: colors.muted)),
            Text(
              widget.password.isEmpty ? '—' : widget.password,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ],
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => setState(() => _open = !_open),
            child: Text(_open ? '隐藏凭证' : '显示凭证'),
          ),
        ],
      ),
    );
  }
}
