import 'package:flutter/material.dart';

/// Lưới thẻ đáp ứng kích thước màn hình và luôn căn đều theo chiều ngang.
class ResponsiveCardGrid extends StatelessWidget {
  const ResponsiveCardGrid({
    super.key,
    required this.children,
    this.spacing = 18,
    this.maxColumnsWide = 3,
    this.mediumBreakpoint = 640,
    this.wideBreakpoint = 940,
  });

  final List<Widget> children;
  final double spacing;
  final int maxColumnsWide;
  final double mediumBreakpoint;
  final double wideBreakpoint;

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) return const SizedBox.shrink();
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : MediaQuery.sizeOf(context).width;
        final columns = maxWidth >= wideBreakpoint
            ? maxColumnsWide
            : maxWidth >= mediumBreakpoint
            ? 2
            : 1;
        final itemWidth = columns == 1
            ? maxWidth
            : (maxWidth - spacing * (columns - 1)) / columns;

        return Wrap(
          alignment: WrapAlignment.center,
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final child in children)
              SizedBox(width: itemWidth, child: child),
          ],
        );
      },
    );
  }
}
