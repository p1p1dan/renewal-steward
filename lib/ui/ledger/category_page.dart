import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/enums.dart';
import '../../providers.dart';
import '../../theme/app_theme.dart';
import '../forms/common_fields.dart';
import '../widgets/confirm.dart';
import '../widgets/placeholders.dart';

class LedgerCategoryPage extends ConsumerStatefulWidget {
  const LedgerCategoryPage({super.key});

  @override
  ConsumerState<LedgerCategoryPage> createState() => _LedgerCategoryPageState();
}

class _LedgerCategoryPageState extends ConsumerState<LedgerCategoryPage> {
  final _name = TextEditingController();
  CategoryApplies _applies = CategoryApplies.expense;
  String? _nameError;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _nameError = '请填写分类名称');
      return;
    }
    final snap = ref.read(snapshotProvider).asData?.value;
    if (snap != null && snap.categories.any((c) => c.name == name)) {
      setState(() => _nameError = '已有同名分类');
      return;
    }
    await ref.read(repositoryProvider).addLedgerCategory(name: name, appliesTo: _applies);
    _name.clear();
    setState(() => _nameError = null);
    if (mounted) {
      showToast(context, '已新建分类');
      // Return the name so "记一笔" can select it.
    }
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(snapshotProvider);
    final colors = AppColors.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('管理分类')),
      body: async.when(
        loading: () => const ListPlaceholder(),
        error: (e, _) => Center(child: Text('加载失败：$e')),
        data: (data) {
          final presets = data.categories.where((c) => c.isPreset).toList();
          final custom = data.categories.where((c) => !c.isPreset).toList();
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
            children: [
              Text('新建分类', style: Theme.of(context).textTheme.titleMedium),
              const FieldLabel('名称', required: true),
              AppTextField(
                controller: _name,
                hint: '例如：办公采购',
                onChanged: (_) {
                  if (_nameError != null) setState(() => _nameError = null);
                },
              ),
              if (_nameError != null)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(_nameError!, style: TextStyle(color: Theme.of(context).colorScheme.error, fontSize: 14)),
                ),
              const FieldLabel('用于'),
              Wrap(
                spacing: 8,
                children: [
                  for (final a in CategoryApplies.values)
                    ChoiceChip(
                      label: Text(a.label),
                      selected: _applies == a,
                      onSelected: (_) => setState(() => _applies = a),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () async {
                  final name = _name.text.trim();
                  await _create();
                  if (name.isNotEmpty && _nameError == null && mounted) {
                    context.pop(name);
                  }
                },
                child: const Text('保存分类'),
              ),
              const SizedBox(height: 24),
              Text('预设分类', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              for (final c in presets) _row(context, c, colors),
              const SizedBox(height: 16),
              Text('自定义分类', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              if (custom.isEmpty)
                Text('还没有自定义分类。', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: colors.muted))
              else
                for (final c in custom) _row(context, c, colors),
            ],
          );
        },
      ),
    );
  }

  Widget _row(BuildContext context, dynamic c, AppColors colors) {
    final disabled = c.isDisabled as bool;
    final preset = c.isPreset as bool;
    final name = c.name as String;
    final applies = CategoryApplies.fromName(c.appliesTo as String);
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: disabled ? colors.muted : null,
                    decoration: disabled ? TextDecoration.lineThrough : null,
                  ),
                ),
                Text(
                  '${applies.label}${disabled ? '  已停用' : ''}${preset ? '  预设' : ''}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: colors.muted),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () async {
              await ref.read(repositoryProvider).updateLedgerCategory(id: c.id as int, isDisabled: !disabled);
            },
            child: Text(disabled ? '启用' : '停用'),
          ),
          if (!preset)
            TextButton(
              onPressed: () async {
                final used = await ref.read(repositoryProvider).categoryIsInUse(name);
                if (used) {
                  if (context.mounted) {
                    showToast(context, '这个分类已有记录，不能删除，只能停用。');
                  }
                  return;
                }
                final ok = await confirmAction(
                  context,
                  title: '删除这个分类？',
                  message: '尚未被记录使用的分类可以删除。',
                  confirmLabel: '删除',
                  destructive: true,
                );
                if (!ok) return;
                await ref.read(repositoryProvider).deleteLedgerCategory(c.id as int);
              },
              child: const Text('删除'),
            ),
        ],
      ),
    );
  }
}
