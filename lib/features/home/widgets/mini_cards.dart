import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../core/theme/noor_colors.dart';
import '../../../core/widgets/glass.dart';

class QiblaMiniCard extends StatelessWidget {
  const QiblaMiniCard({
    super.key,
    required this.qiblaDegrees,
    required this.reducedBlur,
    required this.onTap,
  });

  final double qiblaDegrees;
  final bool reducedBlur;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      height: 178,
      reducedBlur: reducedBlur,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Qibla',
            style: TextStyle(fontSize: 14, color: NoorColors.creamMuted),
          ),
          Expanded(
            child: Center(
              child: SizedBox(
                width: 120,
                height: 120,
                child: CustomPaint(
                  painter: _MiniCompassPainter(qiblaDegrees: qiblaDegrees),
                  child: Center(
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Color(0x33FFFFFF),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        '${qiblaDegrees.round()}°',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniCompassPainter extends CustomPainter {
  _MiniCompassPainter({required this.qiblaDegrees});

  final double qiblaDegrees;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 4;

    final tickPaint = Paint()
      ..color = const Color(0x66FFFFFF)
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;

    for (var deg = 0; deg < 360; deg += 6) {
      final rad = (deg - 90) * math.pi / 180;
      final inner = Offset(
        center.dx + (radius - 7) * math.cos(rad),
        center.dy + (radius - 7) * math.sin(rad),
      );
      final outer = Offset(
        center.dx + radius * math.cos(rad),
        center.dy + radius * math.sin(rad),
      );
      canvas.drawLine(inner, outer, tickPaint);
    }

    // Cardinal letters
    void drawLabel(String text, Offset pos) {
      final tp = TextPainter(
        text: TextSpan(
          text: text,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 11,
            fontWeight: FontWeight.w400,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, pos - Offset(tp.width / 2, tp.height / 2));
    }

    drawLabel('N', Offset(center.dx, center.dy - radius + 16));
    drawLabel('S', Offset(center.dx, center.dy + radius - 16));
    drawLabel('E', Offset(center.dx + radius - 16, center.dy));

    // Gold Qibla arrow pointing at bearing
    final qRad = (qiblaDegrees - 90) * math.pi / 180;
    final shaftStart = Offset(
      center.dx + 22 * math.cos(qRad),
      center.dy + 22 * math.sin(qRad),
    );
    final tip = Offset(
      center.dx + (radius - 2) * math.cos(qRad),
      center.dy + (radius - 2) * math.sin(qRad),
    );

    final arrowPaint = Paint()
      ..color = NoorColors.gold
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(shaftStart, tip, arrowPaint);

    // Arrowhead
    const headLen = 11.0;
    final left = Offset(
      tip.dx - headLen * math.cos(qRad - 0.55),
      tip.dy - headLen * math.sin(qRad - 0.55),
    );
    final right = Offset(
      tip.dx - headLen * math.cos(qRad + 0.55),
      tip.dy - headLen * math.sin(qRad + 0.55),
    );
    final path = Path()
      ..moveTo(tip.dx, tip.dy)
      ..lineTo(left.dx, left.dy)
      ..lineTo(right.dx, right.dy)
      ..close();
    canvas.drawPath(path, Paint()..color = NoorColors.gold);
  }

  @override
  bool shouldRepaint(covariant _MiniCompassPainter oldDelegate) =>
      oldDelegate.qiblaDegrees != qiblaDegrees;
}

class SunPathCard extends StatelessWidget {
  const SunPathCard({
    super.key,
    required this.maghribTime,
    required this.sunriseLabel,
    required this.sunsetLabel,
    required this.progress,
    required this.reducedBlur,
  });

  final String maghribTime;
  final String sunriseLabel;
  final String sunsetLabel;
  final double progress;
  final bool reducedBlur;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      height: 178,
      padding: EdgeInsets.zero,
      reducedBlur: reducedBlur,
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Maghrib',
                  style: TextStyle(fontSize: 14, color: NoorColors.creamMuted),
                ),
                Text(
                  maghribTime,
                  style: const TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.w500,
                    height: 1.15,
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 30,
            height: 60,
            child: CustomPaint(
              painter: _SunArcPainter(progress: progress),
            ),
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 10,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Sunrise $sunriseLabel',
                  style: const TextStyle(fontSize: 11.5, color: Colors.white),
                ),
                Text(
                  'Sunset $sunsetLabel',
                  style: const TextStyle(fontSize: 11.5, color: Colors.white),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SunArcPainter extends CustomPainter {
  _SunArcPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final path = Path()
      ..moveTo(0, h - 6)
      ..cubicTo(w * 0.23, h - 6, w * 0.29, 8, w * 0.5, 8)
      ..cubicTo(w * 0.71, 8, w * 0.77, h - 6, w, h - 6);

    final trackPaint = Paint()
      ..color = const Color(0x66FFFFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(path, trackPaint);

    // Sample point on path for the sun dot
    final metrics = path.computeMetrics().toList();
    if (metrics.isEmpty) return;
    final metric = metrics.first;
    final tangent = metric.getTangentForOffset(metric.length * progress);
    if (tangent == null) return;
    final pos = tangent.position;

    canvas.drawCircle(pos, 17, Paint()..color = const Color(0x33FFFFFF));
    canvas.drawCircle(pos, 9, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant _SunArcPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class NamazProgressCard extends StatelessWidget {
  const NamazProgressCard({
    super.key,
    required this.doneCount,
    required this.reducedBlur,
  });

  final int doneCount;
  final bool reducedBlur;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      height: 178,
      reducedBlur: reducedBlur,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Namaz done',
            style: TextStyle(fontSize: 14, color: NoorColors.creamMuted),
          ),
          const SizedBox(height: 2),
          Text(
            '$doneCount of 5',
            style: const TextStyle(
              fontSize: 34,
              fontWeight: FontWeight.w500,
              height: 1.15,
            ),
          ),
          const Spacer(),
          Row(
            children: List.generate(5, (i) {
              final filled = i < doneCount;
              return Expanded(
                child: AnimatedContainer(
                  duration: Duration(milliseconds: 280 + i * 60),
                  curve: Curves.easeOutCubic,
                  height: 10,
                  margin: EdgeInsets.only(right: i == 4 ? 0 : 4),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(999),
                    color: filled
                        ? NoorColors.mint
                        : NoorColors.glassFillStrong,
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

class TasbihMiniCard extends StatelessWidget {
  const TasbihMiniCard({
    super.key,
    required this.count,
    required this.target,
    required this.reducedBlur,
    required this.onTap,
    required this.onLongPress,
  });

  final int count;
  final int target;
  final bool reducedBlur;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final ratio = target > 0 ? (count / target).clamp(0.0, 1.0) : 0.0;
    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      behavior: HitTestBehavior.opaque,
      child: GlassCard(
        height: 178,
        reducedBlur: reducedBlur,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Tasbih',
              style: TextStyle(fontSize: 14, color: NoorColors.creamMuted),
            ),
            const SizedBox(height: 2),
            Text(
              '$count',
              style: const TextStyle(
                fontSize: 34,
                fontWeight: FontWeight.w500,
                height: 1.15,
              ),
            ),
            Text(
              'of $target',
              style: const TextStyle(
                fontSize: 13,
                color: NoorColors.creamMuted,
              ),
            ),
            const Spacer(),
            Container(
              height: 12,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(999),
                color: const Color(0x33FFFFFF),
              ),
              alignment: Alignment.centerLeft,
              child: AnimatedFractionallySizedBox(
                duration: const Duration(milliseconds: 350),
                curve: Curves.easeOutCubic,
                widthFactor: ratio,
                child: Container(
                  height: 12,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(999),
                    color: NoorColors.gold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
