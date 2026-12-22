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
    this.compactWebItemWidth = 78,
    this.compactWebChildAspectRatio = 0.82,
    this.mainAxisExtent,
    this.rowSpacing = DashboardIconGrid.mainAxisSpacing,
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
    this.compactWebItemWidth = 78,
    this.compactWebChildAspectRatio = 0.82,
    this.mainAxisExtent,
    this.rowSpacing = DashboardIconGrid.mainAxisSpacing,
  }) : children = null;

  final List<Widget>? children;
  final IndexedWidgetBuilder? itemBuilder;
  final int? itemCount;
  final EdgeInsetsGeometry padding;
  final int crossAxisCount;
  final int? maxWebColumns;
  final bool compactWeb;
  final double compactWebItemWidth;
  final double compactWebChildAspectRatio;
  final double? mainAxisExtent;
  final double rowSpacing;

  static const int columnCount = 5;
  static const double crossAxisSpacing = 12;
  static const double mainAxisSpacing = 8;
  static const double childAspectRatio = 0.68;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final responsiveCount = kIsWeb && compactWeb
            ? (constraints.maxWidth / compactWebItemWidth)
                  .floor()
                  .clamp(1, maxWebColumns ?? crossAxisCount)
                  .toInt()
            : crossAxisCount;
        final childAspectRatio = kIsWeb && compactWeb
            ? compactWebChildAspectRatio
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
              mainAxisSpacing: rowSpacing,
              childAspectRatio: childAspectRatio,
              mainAxisExtent: mainAxisExtent,
            ),
            itemCount: itemCount ?? children!.length,
            itemBuilder: itemBuilder ?? (context, index) => children![index],
          ),
        );
      },
    );
  }
}

class DashboardShortcutHoverTile extends StatefulWidget {
  const DashboardShortcutHoverTile({
    super.key,
    required this.color,
    required this.child,
  });

  final Color color;
  final Widget child;

  @override
  State<DashboardShortcutHoverTile> createState() =>
      _DashboardShortcutHoverTileState();
}

class _DashboardShortcutHoverTileState
    extends State<DashboardShortcutHoverTile> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          widget.child,
          AnimatedContainer(
            duration: const Duration(milliseconds: 170),
            curve: Curves.easeOutCubic,
            width: _hovered ? 24 : 0,
            height: 2,
            decoration: BoxDecoration(
              color: widget.color,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ],
      ),
    );
  }
}

class DashboardShortcutLabel extends StatefulWidget {
  const DashboardShortcutLabel({
    super.key,
    required this.label,
    required this.style,
    this.maxLines = 3,
    this.overflow = TextOverflow.visible,
  });

  final String label;
  final TextStyle style;
  final int? maxLines;
  final TextOverflow overflow;

  @override
  State<DashboardShortcutLabel> createState() => _DashboardShortcutLabelState();
}

class _DashboardShortcutLabelState extends State<DashboardShortcutLabel> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: SizedBox(
        width: double.infinity,
        child: Text(
          widget.label,
          textAlign: TextAlign.center,
          maxLines: widget.maxLines,
          softWrap: true,
          overflow: widget.overflow,
          style: widget.style.copyWith(
            decoration: _hovered
                ? TextDecoration.underline
                : widget.style.decoration,
          ),
        ),
      ),
    );
  }
}
