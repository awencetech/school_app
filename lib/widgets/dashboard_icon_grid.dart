import 'package:flutter/material.dart';

class DashboardIconGrid extends StatelessWidget {
  const DashboardIconGrid({
    super.key,
    required this.children,
    this.padding = EdgeInsets.zero,
    this.crossAxisCount = DashboardIconGrid.columnCount,
  }) : itemBuilder = null,
       itemCount = null;

  const DashboardIconGrid.builder({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.padding = EdgeInsets.zero,
    this.crossAxisCount = DashboardIconGrid.columnCount,
  }) : children = null;

  final List<Widget>? children;
  final IndexedWidgetBuilder? itemBuilder;
  final int? itemCount;
  final EdgeInsetsGeometry padding;
  final int crossAxisCount;

  static const int columnCount = 5;
  static const double crossAxisSpacing = 12;
  static const double mainAxisSpacing = 8;
  static const double childAspectRatio = 0.68;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Center(
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: padding,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              crossAxisSpacing: DashboardIconGrid.crossAxisSpacing,
              mainAxisSpacing: 8,
              childAspectRatio: crossAxisCount >= 5 ? 0.68 : 1.05,
            ),
            itemCount: itemCount ?? children!.length,
            itemBuilder: itemBuilder ?? (context, index) => children![index],
          ),
        );
      },
    );
  }
}
