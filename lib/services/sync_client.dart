import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../core/clock.dart';
import '../core/lww.dart';
import '../data/repository.dart';
import '../data/sync_engine.dart';

class SyncException implements Exception {
  SyncException(this.message, {this.statusCode});
  final String message;
  final int? statusCode;
  @override
  String toString() => message;
}

class SyncTestResult {
  const SyncTestResult({required this.ok, this.message = '', this.serverTime});
  final bool ok;
  final String message;
  final String? serverTime;
}

class SyncRunResult {
  const SyncRunResult({
    required this.ok,
    required this.message,
    this.applied = 0,
    this.skipped = 0,
    this.accepted = 0,
  });
  final bool ok;
  final String message;
  final int applied;
  final int skipped;
  final int accepted;
}

String normalizeSyncBase(String raw) {
  var s = raw.trim();
  while (s.endsWith('/')) {
    s = s.substring(0, s.length - 1);
  }
  return s;
}

Uri? syncUri(String base, String path) {
  final b = normalizeSyncBase(base);
  if (b.isEmpty) return null;
  try {
    final uri = Uri.parse(b);
    if (uri.scheme != 'http' && uri.scheme != 'https') return null;
    if (uri.host.isEmpty) return null;
    return uri.replace(path: '${uri.path}$path'.replaceAll('//', '/'));
  } catch (_) {
    return null;
  }
}

Map<String, String> syncHeaders(String token) => {
      'Authorization': 'Bearer ${token.trim()}',
      'X-API-Token': token.trim(),
      'Accept': 'application/json',
      'Content-Type': 'application/json; charset=utf-8',
    };

class SyncClient {
  SyncClient({http.Client? httpClient, Duration timeout = const Duration(seconds: 20)})
      : _http = httpClient ?? http.Client(),
        _timeout = timeout,
        _ownsClient = httpClient == null;

  final http.Client _http;
  final Duration _timeout;
  final bool _ownsClient;

  void close() {
    if (_ownsClient) _http.close();
  }

  Future<SyncTestResult> testConnection({
    required String baseUrl,
    required String token,
  }) async {
    final uri = syncUri(baseUrl, '/v1/status');
    if (uri == null) {
      return const SyncTestResult(ok: false, message: '请填写以 http:// 或 https:// 开头的服务器地址。');
    }
    if (token.trim().isEmpty) {
      return const SyncTestResult(ok: false, message: '请填写 API 密钥。');
    }
    try {
      final res = await _http
          .get(uri, headers: syncHeaders(token))
          .timeout(_timeout);
      if (res.statusCode == 401 || res.statusCode == 403) {
        return const SyncTestResult(ok: false, message: '鉴权失败，请检查 API 密钥。');
      }
      if (res.statusCode >= 400) {
        return SyncTestResult(ok: false, message: '服务器返回 HTTP ${res.statusCode}。');
      }
      final body = _decode(res.body);
      final time = body is Map ? body['serverTime'] as String? : null;
      return SyncTestResult(ok: true, message: '连接成功。', serverTime: time);
    } on TimeoutException {
      return const SyncTestResult(ok: false, message: '连接超时，请检查地址和网络。');
    } catch (e) {
      return SyncTestResult(ok: false, message: '无法连接：$e');
    }
  }

  Future<SyncRunResult> syncAll({
    required String baseUrl,
    required String token,
    required String deviceId,
    required StewardRepository repo,
  }) async {
    final uri = syncUri(baseUrl, '/v1/sync');
    if (uri == null) {
      return const SyncRunResult(ok: false, message: '请填写以 http:// 或 https:// 开头的服务器地址。');
    }
    if (token.trim().isEmpty) {
      return const SyncRunResult(ok: false, message: '请填写 API 密钥。');
    }
    try {
      final engine = SyncEngine(repo);
      final records = await engine.exportRecords(includeDemo: false);
      final payload = jsonEncode({
        'deviceId': deviceId,
        'clientTime': toUtcIso(utcNow()),
        'records': [for (final r in records) r.toJson()],
      });
      final res = await _http
          .post(uri, headers: syncHeaders(token), body: payload)
          .timeout(_timeout);
      if (res.statusCode == 401 || res.statusCode == 403) {
        return const SyncRunResult(ok: false, message: '鉴权失败，请检查 API 密钥。');
      }
      if (res.statusCode >= 400) {
        return SyncRunResult(ok: false, message: '同步失败：HTTP ${res.statusCode} ${_clip(res.body)}');
      }
      final body = _decode(res.body);
      if (body is! Map) {
        return const SyncRunResult(ok: false, message: '服务器返回了无法解析的数据。');
      }
      final incoming = <SyncRecord>[];
      final raw = body['records'];
      if (raw is List) {
        for (final e in raw) {
          if (e is Map) incoming.add(SyncRecord.fromJson(Map<String, dynamic>.from(e)));
        }
      }
      final result = await engine.applyIncoming(incoming);
      final accepted = body['accepted'] is int ? body['accepted'] as int : records.length;
      return SyncRunResult(
        ok: true,
        message: '同步完成：本机应用 ${result.applied} 条，跳过 ${result.skipped} 条。',
        applied: result.applied,
        skipped: result.skipped,
        accepted: accepted,
      );
    } on TimeoutException {
      return const SyncRunResult(ok: false, message: '同步超时，请稍后再试。');
    } catch (e) {
      return SyncRunResult(ok: false, message: '同步失败：$e');
    }
  }

  dynamic _decode(String body) {
    if (body.isEmpty) return null;
    try {
      return jsonDecode(body);
    } catch (_) {
      return null;
    }
  }

  String _clip(String s) {
    final t = s.trim().replaceAll('\n', ' ');
    return t.length <= 120 ? t : '${t.substring(0, 120)}…';
  }
}
