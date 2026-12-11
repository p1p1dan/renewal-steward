import 'mailboxes.dart';

/// A proxy endpoint split out of a pasted line.
///
/// [password] is omitted from [toString] so debug output does not leak it.
class ParsedProxyEndpoint {
  const ParsedProxyEndpoint({
    required this.host,
    required this.port,
    this.username = '',
    this.password = '',
    this.protocol,
    this.hasAuth = false,
  });

  /// User-facing protocol label, such as `SOCKS5` or `HTTP`.
  /// Null when the line did not name a protocol.
  final String? protocol;
  final String host;
  final int port;
  final String username;
  final String password;

  /// True when the line included a username or password section.
  /// A bare `host:port` leaves this false so existing credentials can stay.
  final bool hasAuth;

  @override
  String toString() {
    return 'ParsedProxyEndpoint(protocol: $protocol, host: $host, port: $port, hasAuth: $hasAuth)';
  }
}

/// Splits a pasted proxy line into protocol, host, port, and credentials.
///
/// Recognizes:
/// - `socks5://host:port:username:password`
/// - `scheme://user:pass@host:port` (`http`, `https`, `socks5`, and similar)
/// - `host:port:user:pass`
/// - `user:pass@host:port`
/// - `host:port`
///
/// Surrounding whitespace and blank lines are ignored. Returns null when the
/// line is empty or not one of these shapes. Does not log the input.
ParsedProxyEndpoint? parseProxyEndpoint(String raw) {
  final text = _singleLine(raw);
  if (text == null) return null;

  final schemeSplit = _splitScheme(text);
  if (schemeSplit == null) return null;
  final protocol = _protocolLabel(schemeSplit.scheme);
  final body = schemeSplit.body;
  if (body.isEmpty) return null;

  if (body.startsWith('[')) {
    return _parseBracket(body, protocol);
  }
  if (body.contains('@')) {
    final fromUserinfo = _parseUserinfo(body, protocol);
    if (fromUserinfo != null) return fromUserinfo;
  }
  final fromColon = _parseColonAuth(body, protocol);
  if (fromColon != null) return fromColon;
  return _parseHostPort(body, protocol);
}

class _SchemeSplit {
  const _SchemeSplit(this.scheme, this.body);
  final String? scheme;
  final String body;
}

String? _singleLine(String raw) {
  final lines = raw
      .split(RegExp(r'\r\n|\n|\r'))
      .map((line) => line.trim())
      .where((line) => line.isNotEmpty)
      .toList();
  if (lines.length != 1) return null;
  return lines.single;
}

_SchemeSplit? _splitScheme(String text) {
  final match = RegExp(r'^([A-Za-z][A-Za-z0-9+.-]*)://(.*)$').firstMatch(text);
  if (match != null) {
    return _SchemeSplit(match.group(1), match.group(2) ?? '');
  }
  if (text.contains('://')) return null;
  return _SchemeSplit(null, text);
}

String? _protocolLabel(String? scheme) {
  if (scheme == null || scheme.isEmpty) return null;
  switch (scheme.toLowerCase()) {
    case 'http':
      return 'HTTP';
    case 'https':
      return 'HTTPS';
    case 'socks':
      return 'SOCKS';
    case 'socks4':
      return 'SOCKS4';
    case 'socks4a':
      return 'SOCKS4A';
    case 'socks5':
      return 'SOCKS5';
    case 'socks5h':
      return 'SOCKS5H';
    default:
      return scheme.toUpperCase();
  }
}

class _HostPort {
  const _HostPort(this.host, this.port);
  final String host;
  final int port;
}

ParsedProxyEndpoint? _parseBracket(String body, String? protocol) {
  final end = body.indexOf(']');
  if (end <= 1) return null;
  final host = body.substring(1, end);
  if (!_validIpv6(host)) return null;
  final rest = body.substring(end + 1);
  if (!rest.startsWith(':')) return null;
  final after = rest.substring(1);
  final first = after.indexOf(':');
  if (first < 0) {
    final port = parsePort(_stripOneSlash(after));
    if (port == null) return null;
    return ParsedProxyEndpoint(host: host, port: port, protocol: protocol);
  }
  final port = parsePort(after.substring(0, first));
  if (port == null) return null;
  final creds = after.substring(first + 1);
  final sep = creds.indexOf(':');
  if (sep <= 0) return null;
  return ParsedProxyEndpoint(
    host: host,
    port: port,
    username: creds.substring(0, sep),
    password: creds.substring(sep + 1),
    protocol: protocol,
    hasAuth: true,
  );
}

ParsedProxyEndpoint? _parseUserinfo(String body, String? protocol) {
  final at = body.lastIndexOf('@');
  if (at <= 0 || at >= body.length - 1) return null;
  final userinfo = body.substring(0, at);
  final hostport = _splitHostPort(body.substring(at + 1));
  if (hostport == null) return null;

  final colon = userinfo.indexOf(':');
  final String username;
  final String password;
  if (colon < 0) {
    username = _decodeUserinfo(userinfo);
    password = '';
  } else if (colon == 0) {
    return null;
  } else {
    username = _decodeUserinfo(userinfo.substring(0, colon));
    password = _decodeUserinfo(userinfo.substring(colon + 1));
  }
  if (username.isEmpty) return null;
  return ParsedProxyEndpoint(
    host: hostport.host,
    port: hostport.port,
    username: username,
    password: password,
    protocol: protocol,
    hasAuth: true,
  );
}

/// `host:port:username:password`, where the password may contain extra colons.
ParsedProxyEndpoint? _parseColonAuth(String body, String? protocol) {
  final first = body.indexOf(':');
  if (first <= 0) return null;
  final second = body.indexOf(':', first + 1);
  if (second < 0) return null;
  final third = body.indexOf(':', second + 1);
  if (third < 0) return null;
  final host = body.substring(0, first);
  final port = parsePort(body.substring(first + 1, second));
  final username = body.substring(second + 1, third);
  if (port == null || username.isEmpty || !_validHost(host)) return null;
  return ParsedProxyEndpoint(
    host: host,
    port: port,
    username: username,
    password: body.substring(third + 1),
    protocol: protocol,
    hasAuth: true,
  );
}

ParsedProxyEndpoint? _parseHostPort(String body, String? protocol) {
  final hostport = _splitHostPort(body);
  if (hostport == null) return null;
  return ParsedProxyEndpoint(
    host: hostport.host,
    port: hostport.port,
    protocol: protocol,
  );
}

_HostPort? _splitHostPort(String raw) {
  final text = _stripOneSlash(raw.trim());
  if (text.isEmpty) return null;
  if (text.startsWith('[')) {
    final end = text.indexOf(']');
    if (end <= 1) return null;
    final host = text.substring(1, end);
    if (!_validIpv6(host)) return null;
    final rest = text.substring(end + 1);
    if (!rest.startsWith(':')) return null;
    final portText = rest.substring(1);
    if (portText.contains(':') || portText.contains('/')) return null;
    final port = parsePort(portText);
    if (port == null) return null;
    return _HostPort(host, port);
  }
  final colon = text.lastIndexOf(':');
  if (colon <= 0 || colon == text.length - 1) return null;
  final host = text.substring(0, colon);
  final portText = text.substring(colon + 1);
  if (portText.contains(':') || portText.contains('/') || host.contains('/')) {
    return null;
  }
  if (!_validHost(host)) return null;
  final port = parsePort(portText);
  if (port == null) return null;
  return _HostPort(host, port);
}

String _stripOneSlash(String value) {
  if (value.length > 1 && value.endsWith('/')) {
    return value.substring(0, value.length - 1);
  }
  return value;
}

String _decodeUserinfo(String value) {
  try {
    return Uri.decodeComponent(value);
  } on ArgumentError {
    return value;
  } on FormatException {
    return value;
  }
}

bool _validHost(String host) {
  if (host.isEmpty || host.length > 253) return false;
  final ipv4 = RegExp(r'^(\d{1,3})\.(\d{1,3})\.(\d{1,3})\.(\d{1,3})$')
      .firstMatch(host);
  if (ipv4 != null) {
    for (var i = 1; i <= 4; i++) {
      final n = int.parse(ipv4.group(i)!);
      if (n > 255) return false;
    }
    return true;
  }
  if (host.startsWith('.') || host.endsWith('.') || host.contains('..')) {
    return false;
  }
  return RegExp(
    r'^[A-Za-z0-9](?:[A-Za-z0-9-]{0,61}[A-Za-z0-9])?(?:\.[A-Za-z0-9](?:[A-Za-z0-9-]{0,61}[A-Za-z0-9])?)*$',
  ).hasMatch(host);
}

bool _validIpv6(String host) {
  if (host.isEmpty || host.contains('%')) return false;
  final uri = Uri.tryParse('http://[$host]/');
  if (uri == null) return false;
  return uri.host.contains(':');
}
