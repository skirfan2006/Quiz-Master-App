import 'dart:math' as math;
import 'package:flutter/material.dart';

class ResultDonutChart extends StatelessWidget {
  final int correct;
  final int wrong;
  final int skipped;
  final int total;
  const ResultDonutChart({super.key, required this.correct,
    required this.wrong, required this.skipped, required this.total});

  @override
  Widget build(BuildContext context) {
    final percentage = total == 0 ? 0 : (correct * 100 / total).round();
    return SizedBox(width: 260, height: 260, child: Stack(
      alignment: Alignment.center,
      children: [
        CustomPaint(size: const Size(260, 260), painter: _DonutPainter(
          counts: [correct, wrong, skipped], total: total)),
        Column(mainAxisSize: MainAxisSize.min, children: [
          Text('$percentage%', style: Theme.of(context).textTheme.displayMedium?.copyWith(
              fontWeight: FontWeight.w900, color: const Color(0xFF322E8F))),
          Text('Correct answers', style: Theme.of(context).textTheme.bodyMedium),
          Text('$correct / $total', style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700)),
        ]),
      ],
    ));
  }
}

class _DonutPainter extends CustomPainter {
  final List<int> counts;
  final int total;
  _DonutPainter({required this.counts, required this.total});
  static const colors = [Color(0xFF3A35AA), Color(0xFFFF7C66), Color(0xFF15C9DB)];

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final rect = Rect.fromCircle(center: center, radius: size.width * 0.42);
    final base = Paint()..color = const Color(0xFFEDECF5)
      ..style = PaintingStyle.stroke..strokeWidth = 44;
    canvas.drawArc(rect, 0, 2 * math.pi, false, base);
    if (total == 0) return;
    var start = -math.pi / 2;
    const gap = 0.025;
    for (int i = 0; i < counts.length; i++) {
      if (counts[i] == 0) continue;
      final sweep = (counts[i] / total) * 2 * math.pi;
      final paint = Paint()..color = colors[i]
        ..style = PaintingStyle.stroke..strokeWidth = 44..strokeCap = StrokeCap.butt;
      canvas.drawArc(rect, start + gap / 2, math.max(0, sweep - gap), false, paint);
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter old) =>
      old.total != total || old.counts[0] != counts[0] ||
      old.counts[1] != counts[1] || old.counts[2] != counts[2];
}
