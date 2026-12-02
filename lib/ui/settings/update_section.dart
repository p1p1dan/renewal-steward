import 'package:material_ui/material_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/versioning.dart';
import '../../services/app_update.dart';
import '../../theme/app_theme.dart';
import '../widgets/confirm.dart';

class UpdateSection extends StatefulWidget {
  const UpdateSection({super.key, this.autoCheck = true});

  final bool autoCheck;

  @override
  State<UpdateSection> createState() => UpdateSectionState();
}

class UpdateSectionState extends State<UpdateSection> {
  final _service = AppUpdateService();
  UpdateCheckResult? _result;
  var _checking = false;
  var _installing = false;
  String? _error;
  AppVersion? _current;

  @override
  void initState() {
    super.initState();
    _loadCurrent();
    if (widget.autoCheck) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _check(silent: true));
    }
  }

  @override
  void dispose() {
    _service.close();
    super.dispose();
  }

  Future<void> _loadCurrent() async {
    final v = await _service.currentVersion();
    if (mounted) setState(() => _current = v);
  }

  Future<void> _check({required bool silent}) async {
    if (_checking) return;
    setState(() {
      _checking = true;
      if (!silent) _error = null;
    });
    final result = await _service.check();
    if (!mounted) return;
    setState(() {
      _checking = false;
      _result = result;
      _current = result.current;
      if (!silent) {
        _error = result.hasUpdate ? null : result.error;
      } else if (result.hasUpdate) {
        _error = null;
      }
    });
    if (!silent && mounted && result.hasUpdate == false && result.error == null && !result.repoMissing) {
      showToast(context, '已经是最新版本');
    }
  }

  Future<void> _install() async {
    final release = _result?.update;
    if (release == null) return;
    if (kIsWeb) {
      showToast(context, 'Web 端请刷新页面获取新版。');
      return;
    }
    if (!release.hasApk) {
      if (release.htmlUrl.isNotEmpty) {
        await launchUrl(Uri.parse(release.htmlUrl), mode: LaunchMode.externalApplication);
      } else {
        showToast(context, '这个 Release 没有附带 APK。');
      }
      return;
    }
    setState(() => _installing = true);
    try {
      await _service.downloadAndInstall(release);
      if (mounted) showToast(context, '请在系统安装界面中覆盖安装，本地数据会保留。');
    } catch (e) {
      if (mounted) showToast(context, '无法完成更新，请稍后重试。');
    } finally {
      if (mounted) setState(() => _installing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final current = _current;
    final result = _result;
    final hasUpdate = result?.hasUpdate == true;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (current != null)
          Text('当前版本 ${current.toString()}', style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: 8),
        if (kIsWeb)
          Text('网页版刷新页面即可获取新版。也可以把本页添加到主屏幕。', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: colors.muted))
        else if (hasUpdate) ...[
          Text(
            '发现新版本 ${result!.update!.version}',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
          ),
          if (result.update!.notes.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(result.update!.notes, style: Theme.of(context).textTheme.bodySmall, maxLines: 8, overflow: TextOverflow.ellipsis),
          ],
        ] else if (_error != null)
          Text(_error!, style: Theme.of(context).textTheme.bodyMedium)
        else if (result?.repoMissing == true)
          Text('还没有公开的 Release，暂时无法检查更新。不影响正常使用。', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: colors.muted)),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            FilledButton(
              onPressed: _checking ? null : () => _check(silent: false),
              child: Text(_checking ? '正在检查…' : '检查更新'),
            ),
            if (hasUpdate && !kIsWeb)
              OutlinedButton(
                onPressed: _installing ? null : _install,
                child: Text(_installing ? '正在下载…' : '下载并覆盖安装'),
              ),
            if (hasUpdate && kIsWeb)
              OutlinedButton(
                onPressed: () => showToast(context, '请使用浏览器刷新本页以加载新版。'),
                child: const Text('如何更新'),
              ),
            if (!hasUpdate && _error != null)
              OutlinedButton(
                onPressed: _checking ? null : () => _check(silent: false),
                child: const Text('重试'),
              ),
          ],
        ),
      ],
    );
  }
}
