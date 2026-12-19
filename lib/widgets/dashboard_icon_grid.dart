import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class DashboardIconGrid extends StatelessWidget {
  const DashboardIconGrid({
    super.key,
    required this.children,
    this.padding = EdgeInsets.zero,
    this.crossAxisCount = DashboardIconGrid.columnCount,
    this.maxWebColumns,
    this.compactWeb = false,
  }) : itemBuilder = null,
       itemCount = null;

  const DashboardIconGrid.builder({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.padding = EdgeInsets.zero,
    this.crossAxisCount = DashboardIconGrid.columnCount,
    this.maxWebColumns,
    this.compactWeb = false,
  }) : children = null;

  final List<Widget>? children;
  final IndexedWidgetBuilder? itemBuilder;
  final int? itemCount;
  final EdgeInsetsGeometry padding;
  final int crossAxisCount;
  final int? maxWebColumns;
  final bool compactWeb;

  static const int columnCount = 5;
  static const double crossAxisSpacing = 12;
  static const double mainAxisSpacing = 8;
  static const double childAspectRatio = 0.68;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final responsiveCount = kIsWeb && compactWeb
            ? (constraints.maxWidth / 78)
                  .floor()
                  .clamp(1, maxWebColumns ?? crossAxisCount)
                  .toInt()
            : crossAxisCount;
        final childAspectRatio = kIsWeb && compactWeb
            ? 0.82
            : crossAxisCount >= 5
            ? 0.68
            : 1.05;
        return Center(
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: padding,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: responsiveCount,
              crossAxisSpacing: kIsWeb && compactWeb
                  ? 6
                  : DashboardIconGrid.crossAxisSpacing,
              mainAxisSpacing: 8,
              childAspectRatio: childAspectRatio,
            ),
            itemCount: itemCount ?? children!.length,
            itemBuilder: itemBuilder ?? (context, index) => children![index],
          ),
        );
      },
    );
  }
}
