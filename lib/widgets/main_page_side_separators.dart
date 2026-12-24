import 'package:flutter/material.dart';

class MainPageSideSeparators extends StatelessWidget {
  const MainPageSideSeparators({
    super.key,
    required this.child,
    this.enabled = true,
  });

  final Widget child;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    if (!enabled) return child;

    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned.fill(child: child),
        const Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(painter: _MainPageSideSeparatorPainter()),
          ),
        ),
      ],
    );
  }
}

class _MainPageSideSeparatorPainter extends CustomPainter {
  const _MainPageSideSeparatorPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final inset = size.width < 48 ? size.width / 4 : 12.0;
    final paint = Paint()
      ..color = const Color(0x55303C5C)
      ..strokeWidth = 1;

    canvas.drawLine(Offset(inset, 0), Offset(inset, size.height), paint);
    canvas.drawLine(
      Offset(size.width - inset, 0),
      Offset(size.width - inset, size.height),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _MainPageSideSeparatorPainter oldDelegate) =>
      false;
}
