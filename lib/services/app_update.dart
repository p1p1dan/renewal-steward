
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';

import '../core/versioning.dart';
import 'dart:convert';

const kDefaultUpdateRepo = 'p1p1dan/renewal-steward';

class ReleaseUpdate {
  const ReleaseUpdate({
    required this.repo,
    required this.tag,
    required this.version,
    required this.notes,
    required this.htmlUrl,
    this.apkUrl,
    this.apkName,
  });

  final String repo;
  final String tag;
  final AppVersion version;
  final String notes;
  final String htmlUrl;
  final String? apkUrl;
  final String? apkName;

  bool get hasApk => apkUrl != null && apkUrl!.isNotEmpty;
}

class UpdateCheckResult {
  const UpdateCheckResult({
    required this.current,
    this.latest,
    this.update,
    this.error,
    this.repoMissing = false,
  });

  final AppVersion current;
  final AppVersion? latest;
  final ReleaseUpdate? update;
  final String? error;
  final bool repoMissing;

  bool get hasUpdate =>
      update != null && current.isOlderThan(update!.version);
}

class AppUpdateService {
  AppUpdateService({
    this.repo = kDefaultUpdateRepo,
    http.Client? client,
  }) : _client = client ?? http.Client();

  final String repo;
  final http.Client _client;

  static const _channel = MethodChannel('renewal_steward/installer');

  Future<AppVersion> currentVersion() async {
    final info = await PackageInfo.fromPlatform();
    return AppVersion(
      name: info.version,
      code: int.tryParse(info.buildNumber) ?? 0,
    );
  }

  Future<UpdateCheckResult> check({String? repoOverride}) async {
    final current = await currentVersion();
    final slug = (repoOverride ?? repo).trim();
    if (slug.isEmpty) {
      return UpdateCheckResult(current: current, error: '尚未配置更新仓库。');
    }
    final uri = Uri.https('api.github.com', '/repos/$slug/releases/latest');
    try {
      final res = await _client.get(
        uri,
        headers: {
          'Accept': 'application/vnd.github+json',
          'User-Agent': 'renewal-steward',
        },
      );
      if (res.statusCode == 404) {
        return UpdateCheckResult(
          current: current,
          repoMissing: true,
          error: '还没有公开的 Release，暂时无法检查更新。',
        );
      }
      if (res.statusCode != 200) {
        return UpdateCheckResult(
          current: current,
          error: '无法读取 Release（HTTP ${res.statusCode}）。',
        );
      }
      final body = jsonDecode(res.body);
      if (body is! Map) {
        return UpdateCheckResult(current: current, error: '无法读取 Release。');
      }
      final tag = '${body['tag_name'] ?? ''}';
      final notes = '${body['body'] ?? ''}';
      final htmlUrl = '${body['html_url'] ?? ''}';
      String? apkUrl;
      String? apkName;
      final assets = body['assets'];
      if (assets is List) {
        for (final a in assets) {
          if (a is! Map) continue;
          final name = '${a['name'] ?? ''}';
          final url = '${a['browser_download_url'] ?? ''}';
          if (name.toLowerCase().endsWith('.apk') && url.isNotEmpty) {
            apkUrl = url;
            apkName = name;
            break;
          }
        }
      }
      final version = AppVersion.tryParse(raw: '$tag\n$notes') ??
          AppVersion.parseLoose(tag);
      final update = ReleaseUpdate(
        repo: slug,
        tag: tag,
        version: version,
        notes: notes.trim(),
        htmlUrl: htmlUrl,
        apkUrl: apkUrl,
        apkName: apkName,
      );
      return UpdateCheckResult(current: current, latest: version, update: update);
    } catch (e) {
      return UpdateCheckResult(
        current: current,
        error: '无法读取 Release，请检查网络后重试。',
      );
    }
  }

  /// Download an APK and ask the system to install it (Android only).
  Future<String> downloadAndInstall(ReleaseUpdate release) async {
    if (kIsWeb) {
      throw StateError('Web 端请刷新页面获取新版，不走 APK。');
    }
    if (!Platform.isAndroid) {
      throw StateError('仅 Android 支持覆盖安装 APK。');
    }
    final url = release.apkUrl;
    if (url == null || url.isEmpty) {
      throw StateError('这个 Release 没有附带 APK。');
    }
    final dir = await getTemporaryDirectory();
    final name = release.apkName ?? 'renewal-steward-update.apk';
    final file = File('${dir.path}/$name');
    final res = await _client.get(Uri.parse(url), headers: {
      'User-Agent': 'renewal-steward',
      'Accept': 'application/octet-stream',
    });
    if (res.statusCode != 200) {
      throw StateError('下载安装包失败（HTTP ${res.statusCode}）。');
    }
    await file.writeAsBytes(res.bodyBytes, flush: true);
    final ok = await _channel.invokeMethod<bool>('installApk', {'path': file.path});
    if (ok != true) {
      throw StateError('无法打开安装界面。请允许本应用安装未知来源应用后重试。');
    }
    return file.path;
  }

  void close() {
    _client.close();
  }
}
