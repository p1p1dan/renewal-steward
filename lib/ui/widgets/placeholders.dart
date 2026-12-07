
import 'package:material_ui/material_ui.dart';

import '../../theme/app_theme.dart';

/// Equal-height placeholders used while the snapshot is loading.
class BlockPlaceholder extends StatelessWidget {
  const BlockPlaceholder({super.key, this.height = 72, this.margin});

  final double height;
  final EdgeInsetsGeometry? margin;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Container(
      margin: margin ?? const EdgeInsets.only(bottom: 10),
      height: height,
      decoration: BoxDecoration(
        color: colors.divider.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(AppStyle.of(context).radiusSm),
      ),
    );
  }
}

class DashboardPlaceholder extends StatelessWidget {
  const DashboardPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.fromLTRB(20, 12, 20, 32),
      children: [
        BlockPlaceholder(height: 88),
        BlockPlaceholder(height: 96),
        BlockPlaceholder(height: 140),
        BlockPlaceholder(height: 56),
        BlockPlaceholder(height: 56),
        BlockPlaceholder(height: 56),
      ],
    );
  }
}

class ListPlaceholder extends StatelessWidget {
  const ListPlaceholder({super.key, this.rows = 6});

  final int rows;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: [
        for (var i = 0; i < rows; i++) const BlockPlaceholder(height: 64),
      ],
    );
  }
}
