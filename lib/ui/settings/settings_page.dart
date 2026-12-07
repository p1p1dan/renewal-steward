import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/dates.dart';
import '../../core/enums.dart';
import '../../core/fx.dart';
import '../../core/money.dart';
import '../../core/pin.dart';
import '../../data/backup.dart';
import '../../providers.dart';
import '../widgets/confirm.dart';
import '../widgets/section_header.dart';
import 'skin_section.dart';
import 'update_section.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final snap = ref.watch(snapshotProvider).asData?.value;

    return Scaffold(
      appBar: AppBar(title: const Text('我的')),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final sections = <Widget>[
            const SectionHeader('展示币种与汇率'),
            const _DisplayCurrencyCard(),
            const SectionHeader('视图'),
            Card(
              child: Column(
                children: [
                  for (final entry in const [
                    (ThemeMode.system, '跟随系统'),
                    (ThemeMode.light, '浅色'),
                    (ThemeMode.dark, '深色'),
                  ])
                    ListTile(
                      title: Text(entry.$2),
                      trailing: Icon(
                        settings.themeMode == entry.$1
                            ? Icons.check_circle
                            : Icons.circle_outlined,
                        color: settings.themeMode == entry.$1
                            ? Theme.of(context).colorScheme.primary
                            : null,
                      ),
                      onTap: () => ref
                          .read(settingsProvider.notifier)
                          .setTheme(entry.$1),
                    ),
                  const SkinSection(),
                ],
              ),
            ),
            const SectionHeader('PIN 与本地通知'),
            Card(
              child: Column(
                children: [
                  SwitchListTile(
                    title: const Text('启用 PIN 锁'),
                    subtitle: const Text('离开应用后再回来需要输入 PIN。PIN 只存在本机。'),
                    value: settings.hasPin,
                    onChanged: (v) async {
                      if (v) {
                        await _setPin(context, ref);
                      } else {
                        final ok = await confirmAction(
                          context,
                          title: '关闭应用锁？',
                          message: '关闭后打开应用将不再要求 PIN。',
                        );
                        if (ok) {
                          await ref
                              .read(settingsProvider.notifier)
                              .disablePin();
                        }
                      }
                    },
                  ),
                  if (settings.hasPin)
                    ListTile(
                      title: const Text('修改 PIN'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => _setPin(context, ref),
                    ),
                  SwitchListTile(
                    title: const Text('本地通知提醒'),
                    subtitle: Text(
                      defaultTargetPlatform == TargetPlatform.android
                          ? '在到期前于本机推送（不经过云）。请允许通知权限。'
                          : '网页版在页面内展示到期事项，本轮不承诺系统推送。',
                    ),
                    value: settings.notificationsEnabled,
                    onChanged: (v) =>
                        ref.read(settingsProvider.notifier).setNotifications(v),
                  ),
                ],
              ),
            ),
            const SectionHeader('JSON 备份与恢复'),
            Card(
              child: Column(
                children: [
                  ListTile(
                    title: const Text('备份到文件'),
                    subtitle: const Text('包含全部资源与关联关系，是普通本地文件，请自行妥善保存。'),
                    onTap: snap == null ? null : () => _export(context, snap),
                  ),
                  ListTile(
                    title: const Text('从文件恢复'),
                    subtitle: const Text('可选择覆盖全部数据，或合并追加到现有记录。'),
                    onTap: () => _import(context, ref),
                  ),
                ],
              ),
            ),
            const SectionHeader('自托管同步'),
            const _SyncSettingsCard(),
            const SectionHeader('演示数据'),
            Card(
              child: SwitchListTile(
                title: const Text('载入演示数据'),
                subtitle: const Text(
                  '默认关闭。打开后会加入一套虚构记录，方便先熟悉界面。关闭将只删除演示记录，你自己的数据不受影响。',
                ),
                value: settings.demoEnabled,
                onChanged: (v) async {
                  await ref.read(settingsProvider.notifier).setDemoEnabled(v);
                  if (context.mounted) {
                    showToast(context, v ? '已载入演示数据' : '已移除演示数据');
                  }
                },
              ),
            ),
            const SectionHeader('检查更新'),
            const Card(
              child: Padding(
                padding: EdgeInsets.fromLTRB(16, 12, 16, 16),
                child: UpdateSection(),
              ),
            ),
          ];
          if (constraints.maxWidth < 900) {
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 40),
              children: sections,
            );
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(28, 4, 28, 40),
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: Column(children: sections.sublist(0, 6))),
                  const SizedBox(width: 24),
                  Expanded(child: Column(children: sections.sublist(6))),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

Future<void> _setPin(BuildContext context, WidgetRef ref) async {
  final pin = await showDialog<String>(
    context: context,
    builder: (ctx) => const _PinDialog(),
  );
  if (pin == null || !context.mounted) return;
  try {
    await ref.read(settingsProvider.notifier).enablePin(pin);
    if (context.mounted) showToast(context, 'PIN 已设置');
  } catch (e) {
    if (context.mounted) showToast(context, '设置失败：$e');
  }
}

class _PinDialog extends StatefulWidget {
  const _PinDialog();
  @override
  State<_PinDialog> createState() => _PinDialogState();
}

class _PinDialogState extends State<_PinDialog> {
  final _a = TextEditingController();
  final _b = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _a.dispose();
    _b.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('设置 PIN'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _a,
            obscureText: true,
            keyboardType: TextInputType.number,
            maxLength: kPinMaxLength,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: const InputDecoration(
              labelText: '输入 PIN',
              counterText: '',
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _b,
            obscureText: true,
            keyboardType: TextInputType.number,
            maxLength: kPinMaxLength,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: InputDecoration(
              labelText: '再输一次',
              errorText: _error,
              counterText: '',
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('取消'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(72, 40)),
          onPressed: () {
            if (!isValidPin(_a.text)) {
              setState(() => _error = '请输入 $kPinMinLength–$kPinMaxLength 位数字');
              return;
            }
            if (_a.text != _b.text) {
              setState(() => _error = '两次输入不一致');
              return;
            }
            Navigator.pop(context, _a.text);
          },
          child: const Text('确定'),
        ),
      ],
    );
  }
}

Future<void> _export(BuildContext context, dynamic snap) async {
  final json = encodeBackup(snap, exportedAt: DateTime.now());
  final name = '续费管家备份-${formatIso(today())}.json';
  try {
    await SharePlus.instance.share(
      ShareParams(
        files: [
          XFile.fromData(
            Uint8List.fromList(utf8.encode(json)),
            mimeType: 'application/json',
            name: name,
          ),
        ],
        subject: name,
        text: '续费管家本地备份，请自行妥善保存。',
        fileNameOverrides: [name],
      ),
    );
  } catch (e) {
    if (context.mounted) showToast(context, '导出失败：$e');
  }
}

Future<void> _import(BuildContext context, WidgetRef ref) async {
  final picked = await FilePicker.pickFiles(
    type: FileType.custom,
    allowedExtensions: const ['json'],
  );
  if (picked.isEmpty) return;
  final file = picked.first;
  final String raw;
  try {
    raw = utf8.decode(await file.readAsBytes());
  } catch (e) {
    if (context.mounted) showToast(context, '无法读取文件：$e');
    return;
  }

  if (!context.mounted) return;
  final mode = await showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('如何导入？'),
      content: const Text('「覆盖」会先清空当前全部记录再导入。「合并」会把备份追加为新记录，并尽量保留关联。'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('取消'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx, 'merge'),
          child: const Text('合并'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(72, 40)),
          onPressed: () => Navigator.pop(ctx, 'replace'),
          child: const Text('覆盖'),
        ),
      ],
    ),
  );
  if (mode == null) return;
  try {
    final n = await ref
        .read(settingsProvider.notifier)
        .importBackupJson(raw, replace: mode == 'replace');
    if (context.mounted) showToast(context, '已导入 $n 条记录');
  } catch (e) {
    if (context.mounted) showToast(context, '导入失败：$e');
  }
}

class _SyncSettingsCard extends ConsumerStatefulWidget {
  const _SyncSettingsCard();
  @override
  ConsumerState<_SyncSettingsCard> createState() => _SyncSettingsCardState();
}

class _SyncSettingsCardState extends ConsumerState<_SyncSettingsCard> {
  late final TextEditingController _url;
  late final TextEditingController _token;
  var _busy = false;
  var _hideToken = true;
  var _editing = false;

  @override
  void initState() {
    super.initState();
    final s = ref.read(settingsProvider);
    _url = TextEditingController(text: s.syncBaseUrl);
    _token = TextEditingController(text: s.syncToken);
  }

  @override
  void dispose() {
    _url.dispose();
    _token.dispose();
    super.dispose();
  }

  Future<void> _persist({bool? enabled}) async {
    await ref
        .read(settingsProvider.notifier)
        .setSyncConfig(
          baseUrl: _url.text.trim(),
          token: _token.text.trim(),
          enabled: enabled,
        );
  }

  Future<void> _test() async {
    await _persist();
    setState(() => _busy = true);
    final result = await ref
        .read(settingsProvider.notifier)
        .testSyncConnection();
    if (!mounted) return;
    setState(() => _busy = false);
    showToast(context, result.message);
  }

  Future<void> _sync() async {
    await _persist();
    setState(() => _busy = true);
    final result = await ref.read(settingsProvider.notifier).runSync();
    if (!mounted) return;
    setState(() => _busy = false);
    showToast(context, result.message);
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final scheme = Theme.of(context).colorScheme;
    final last = settings.lastSyncAt;
    String lastLabel = '尚未同步';
    if (last != null) {
      final local = last.toLocal();
      lastLabel =
          '上次同步：${local.year.toString().padLeft(4, '0')}-${local.month.toString().padLeft(2, '0')}-${local.day.toString().padLeft(2, '0')} ${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}';
    }
    if (settings.hasSyncConfig && !_editing) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                settings.syncEnabled
                    ? '已配置自托管同步，并已开启自动对账。$lastLabel'
                    : '已配置自托管同步，当前未开启自动对账。$lastLabel',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  TextButton(
                    onPressed: () => setState(() => _editing = true),
                    child: const Text('修改同步设置'),
                  ),
                  TextButton(
                    onPressed: _busy ? null : _sync,
                    child: Text(_busy ? '正在同步…' : '立即同步'),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    }
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '把数据放在你自己的服务器上，之后可以用 API 让机器人代为增改。未填写服务器时，行为与现在完全一致，全部只留在本机。',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant, height: 1.45),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _url,
              keyboardType: TextInputType.url,
              autocorrect: false,
              decoration: const InputDecoration(
                labelText: '服务器地址',
                hintText:
                    'https://renewal.example.com 或 http://192.168.1.8:8787',
              ),
              onEditingComplete: _persist,
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _token,
              obscureText: _hideToken,
              autocorrect: false,
              enableSuggestions: false,
              decoration: InputDecoration(
                labelText: 'API 密钥',
                hintText: '与服务器 API_TOKEN 相同',
                suffixIcon: IconButton(
                  tooltip: _hideToken ? '显示' : '隐藏',
                  onPressed: () => setState(() => _hideToken = !_hideToken),
                  icon: Icon(
                    _hideToken
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                  ),
                ),
              ),
              onEditingComplete: _persist,
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('开启同步'),
              subtitle: const Text('打开后，每次进入应用会自动与服务器对账。首次同步会把本机已有数据上传。'),
              value: settings.syncEnabled,
              onChanged: (v) async {
                await _persist(enabled: v);
                if (v && context.mounted) {
                  await _sync();
                }
              },
            ),
            Text(
              lastLabel,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _busy ? null : _test,
                    child: const Text('测试连接'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: _busy ? null : _sync,
                    child: Text(_busy ? '正在同步…' : '立即同步'),
                  ),
                ),
                if (_editing)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton(
                      onPressed: () async {
                        await _persist();
                        if (mounted) setState(() => _editing = false);
                      },
                      child: const Text('完成'),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DisplayCurrencyCard extends ConsumerStatefulWidget {
  const _DisplayCurrencyCard();

  @override
  ConsumerState<_DisplayCurrencyCard> createState() =>
      _DisplayCurrencyCardState();
}

class _DisplayCurrencyCardState extends ConsumerState<_DisplayCurrencyCard> {
  late final TextEditingController _usd;
  late final TextEditingController _cad;
  late final TextEditingController _jpy100;

  @override
  void initState() {
    super.initState();
    final fx = ref.read(settingsProvider).fxTable;
    _usd = TextEditingController(
      text: formatFxRate(fx.cnyPer(MoneyCurrency.usd)),
    );
    _cad = TextEditingController(
      text: formatFxRate(fx.cnyPer(MoneyCurrency.cad)),
    );
    _jpy100 = TextEditingController(
      text: formatFxRate(fx.cnyPer(MoneyCurrency.jpy) * 100),
    );
  }

  @override
  void dispose() {
    _usd.dispose();
    _cad.dispose();
    _jpy100.dispose();
    super.dispose();
  }

  void _syncControllers(FxTable fx) {
    _usd.text = formatFxRate(fx.cnyPer(MoneyCurrency.usd));
    _cad.text = formatFxRate(fx.cnyPer(MoneyCurrency.cad));
    _jpy100.text = formatFxRate(fx.cnyPer(MoneyCurrency.jpy) * 100);
  }

  Future<void> _saveRates() async {
    final usd = parseMoney(_usd.text);
    final cad = parseMoney(_cad.text);
    final jpy100 = parseMoney(_jpy100.text);
    if (usd == null ||
        usd <= 0 ||
        cad == null ||
        cad <= 0 ||
        jpy100 == null ||
        jpy100 <= 0) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('请输入有效的正数汇率')));
      return;
    }
    await ref
        .read(settingsProvider.notifier)
        .setFxRates(cnyPerUsd: usd, cnyPerCad: cad, cnyPerJpy: jpy100 / 100);
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('已保存汇率（仅本机）')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            Text('改展示币种', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 4),
            Text(
              '首页预估和流水合计按此币种换算',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            ),
            for (final c in sortCurrencies(MoneyCurrency.values))
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(c.label),
                trailing: Icon(
                  settings.displayCurrency == c
                      ? Icons.check_circle
                      : Icons.circle_outlined,
                  color: settings.displayCurrency == c ? scheme.primary : null,
                ),
                onTap: () =>
                    ref.read(settingsProvider.notifier).setDisplayCurrency(c),
              ),
            const SizedBox(height: 4),
            Text(
              '每条流水和资产费用仍按原币种存储，不会改同步数据。合计前会按下面的汇率换算，不会把未换算的不同币种直接相加。',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant, height: 1.4),
            ),
            const SizedBox(height: 16),
            Text(
              '对人民币汇率（1 外币或 100 日元兑多少人民币）',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _usd,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: '1 美元 = ？人民币',
                prefixText: 'USD  ',
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _cad,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: '1 加元 = ？人民币',
                prefixText: 'CAD  ',
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _jpy100,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: '100 日元 = ？人民币',
                prefixText: 'JPY  ',
              ),
            ),
            const SizedBox(height: 8),
            Text(
              settings.fxTable.userEdited
                  ? '当前为自定义汇率。默认中间价来源：${FxTable.officialSource}（${FxTable.officialSourceDate}）。'
                  : '默认采用${FxTable.officialSource}（${FxTable.officialSourceDate}）。汇率只保存在本机。',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant, height: 1.4),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.tonal(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(88, 40),
                  ),
                  onPressed: _saveRates,
                  child: const Text('保存汇率'),
                ),
                TextButton(
                  onPressed: () async {
                    await ref.read(settingsProvider.notifier).resetFxRates();
                    _syncControllers(ref.read(settingsProvider).fxTable);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('已恢复中间价默认值')),
                      );
                    }
                  },
                  child: const Text('恢复中间价'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
