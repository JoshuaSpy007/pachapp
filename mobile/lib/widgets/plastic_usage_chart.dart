import 'dart:math';
import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../models/models.dart';

class PlasticUsageChart extends StatelessWidget {
  final List<MonthlyPlasticBar> bars;
  final double limitKg;
  final String limitLabel;

  const PlasticUsageChart({
    super.key,
    required this.bars,
    required this.limitKg,
    required this.limitLabel,
  });

  @override
  Widget build(BuildContext context) {
    final maxBar = bars.fold<double>(0, (prev, b) => max(prev, b.kg));
    final chartMax = max(max(maxBar, limitKg) * 1.25, 1.0);

    return SizedBox(
      height: 156,
      child: CustomPaint(
        painter: _DashedLimitPainter(limitKg: limitKg, maxKg: chartMax, limitText: '$limitLabel: ${limitKg.toStringAsFixed(1)} kg'),
        child: Padding(
          padding: const EdgeInsets.only(top: 18),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: bars.map((bar) {
              final ratio = (bar.kg / chartMax).clamp(0.0, 1.0);
              final barColor = switch (bar.statusLevel) {
                'ABOVE' => PachColors.chartRed,
                'NEAR' => PachColors.chartOrange,
                _ => PachColors.chartGreen,
              };
              return Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    SizedBox(
                      height: 92,
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: Container(
                          width: 44,
                          height: max(bar.kg > 0 ? 8.0 : 2.0, 92 * ratio),
                          decoration: BoxDecoration(
                            color: bar.kg > 0 ? barColor : PachColors.border,
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      bar.monthLabel,
                      style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: PachColors.textPrimary),
                    ),
                    Text(
                      '(${bar.kg.toStringAsFixed(1)} kg)',
                      style: const TextStyle(fontSize: 11.5, color: PachColors.textSecondary),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}

class _DashedLimitPainter extends CustomPainter {
  final double limitKg;
  final double maxKg;
  final String limitText;

  _DashedLimitPainter({required this.limitKg, required this.maxKg, required this.limitText});

  @override
  void paint(Canvas canvas, Size size) {
    const double chartTop = 18;
    const double chartHeight = 92;
    const double baselineY = chartTop + chartHeight;

    // Baseline
    final basePaint = Paint()
      ..color = PachColors.border
      ..strokeWidth = 1;
    canvas.drawLine(const Offset(8, baselineY), Offset(size.width - 8, baselineY), basePaint);

    // Limit dashed line
    final ratio = (limitKg / maxKg).clamp(0.0, 1.0);
    final lineY = baselineY - (chartHeight * ratio);
    final dashPaint = Paint()
      ..color = PachColors.textMuted.withValues(alpha: 0.7)
      ..strokeWidth = 1.2;

    double x = 8;
    while (x < size.width - 8) {
      canvas.drawLine(Offset(x, lineY), Offset(min(x + 5, size.width - 8), lineY), dashPaint);
      x += 9;
    }

    // Limit label
    final tp = TextPainter(
      text: TextSpan(
        text: limitText,
        style: const TextStyle(fontSize: 11, color: PachColors.textSecondary, fontWeight: FontWeight.w500),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(10, lineY - tp.height - 4));
  }

  @override
  bool shouldRepaint(covariant _DashedLimitPainter old) =>
      old.limitKg != limitKg || old.maxKg != maxKg || old.limitText != limitText;
}
