import 'package:flutter/material.dart';

import '../common/rental_design.dart';
import '../common/widgets/rental_brand_mark.dart';

class LoginHero extends StatelessWidget {
  const LoginHero({super.key, this.roominess = 1});

  /// A viewport-derived value: 0 is compact, 1 preserves the regular hero.
  final double roominess;

  @override
  Widget build(BuildContext context) {
    final scale = roominess.clamp(0.0, 1.0).toDouble();
    double space(double compact, double regular) =>
        compact + (regular - compact) * scale;
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: ColoredBox(
        color: RentalDesign.ink,
        child: Stack(
          children: [
            const Positioned.fill(child: CustomPaint(painter: _RoadLines())),
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: space(16, 24),
                vertical: space(12, 20),
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: space(150, 222)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ConstrainedBox(
                      constraints: BoxConstraints(minHeight: space(34, 48)),
                      child: Row(
                        children: [
                          RentalBrandMark(size: space(28, 32)),
                          const SizedBox(width: 10),
                          Flexible(
                            child: Text(
                              'Cycle Rider',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: space(15, 17),
                                fontWeight: FontWeight.w800,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: space(10, 22)),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: space(12, 18),
                        vertical: space(4, 6),
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF30332D),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        'RIDER',
                        style: TextStyle(
                          color: RentalDesign.lime,
                          fontSize: space(10, 11),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    SizedBox(height: space(6, 8)),
                    Text(
                      'Welcome back',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: space(24, 31),
                        fontWeight: FontWeight.w800,
                        height: 1.12,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Your ride. Your rental.',
                      style: TextStyle(
                        color: const Color(0xFFC7CBC2),
                        fontSize: space(13, 15),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Decorative road motif, independent of the form and responsive to width.
class _RoadLines extends CustomPainter {
  const _RoadLines();
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF363A33)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    for (final offset in [0.0, 10.0]) {
      final y = size.height * .83 + offset;
      final path = Path()
        ..moveTo(size.width * .07, y)
        ..cubicTo(
          size.width * .24,
          y - 43,
          size.width * .34,
          y + 10,
          size.width * .52,
          y - 38,
        )
        ..cubicTo(
          size.width * .71,
          y - 98,
          size.width * .81,
          y - 82,
          size.width * .93,
          y - 32,
        );
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _RoadLines oldDelegate) => false;
}
