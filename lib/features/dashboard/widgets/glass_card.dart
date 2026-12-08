import 'dart:ui';

import 'package:material_ui/material_ui.dart';

/// Light grey page with soft blue-grey circles.
/// Glass only looks like glass when there is something behind it to blur.
class GlassBackground extends StatelessWidget {
  const GlassBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: const Color(0xFFEBEBED),
      child: Stack(
        children: [
          _blob(top: 90, left: -70, size: 180),
          _blob(top: -40, right: -50, size: 200),
          _blob(top: 360, right: -60, size: 160),
          _blob(bottom: 40, left: -30, size: 170),
          Positioned.fill(child: child),
        ],
      ),
    );
  }

  Widget _blob({
    double? top,
    double? left,
    double? right,
    double? bottom,
    required double size,
  }) {
    return Positioned(
      top: top,
      left: left,
      right: right,
      bottom: bottom,
      child: ImageFiltered(
        imageFilter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          width: size,
          height: size,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: Color(0xFFBDC0D0),
          ),
        ),
      ),
    );
  }
}

class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding,
    this.borderRadius = 24,
    this.showShadow = true,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final double borderRadius;
  final bool showShadow;

  @override
  Widget build(BuildContext context) {
    final BorderRadius radius = BorderRadius.circular(borderRadius);

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: showShadow
            ? const [
                BoxShadow(
                  color: Color(0x14000000),
                  blurRadius: 16,
                  offset: Offset(0, 6),
                  // Keeps the shadow from greying the inside of the glass.
                  blurStyle: BlurStyle.outer,
                ),
              ]
            : const [],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: BackdropFilter.grouped(
          filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
          child: CustomPaint(
            foregroundPainter: _GlassBorderPainter(borderRadius),
            child: Container(
              padding: padding,
              color: Colors.white.withValues(alpha: 0.45),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

/// Edge highlight: bright at two corners, faint in between.
class _GlassBorderPainter extends CustomPainter {
  const _GlassBorderPainter(this.radius);

  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = Offset.zero & size;
    final Paint paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.white,
          Colors.white.withValues(alpha: 0.25),
          Colors.white.withValues(alpha: 0.9),
        ],
      ).createShader(rect);

    canvas.drawRRect(
      RRect.fromRectAndRadius(rect.deflate(0.75), Radius.circular(radius)),
      paint,
    );
  }

  @override
  bool shouldRepaint(_GlassBorderPainter old) => old.radius != radius;
}

/// Floating pill navigation bar with an orange active circle.
class GlassNavBar extends StatelessWidget {
  const GlassNavBar({super.key, required this.index, required this.onTap});

  final int index;
  final ValueChanged<int> onTap;

  static const List<IconData> _icons = [
    Icons.home_outlined,
    Icons.assignment_outlined,
    Icons.auto_awesome_outlined,
    Icons.explore_outlined,
    Icons.person_outline,
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      minimum: const EdgeInsets.fromLTRB(24, 0, 24, 16),
      child: GlassCard(
        borderRadius: 40,
        padding: const EdgeInsets.all(6),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (int i = 0; i < _icons.length; i++)
              GestureDetector(
                onTap: () => onTap(i),
                child: Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: i == index
                        ? const LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Color(0xFFFF9500), Color(0xFFEB6200)],
                          )
                        : null,
                  ),
                  child: Icon(
                    _icons[i],
                    color: i == index ? Colors.white : Colors.black87,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
