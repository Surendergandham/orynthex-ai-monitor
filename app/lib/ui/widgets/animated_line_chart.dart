import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:orynthex_monitor/core/theme.dart';
import 'package:orynthex_monitor/core/threshold_config.dart';
import 'package:orynthex_monitor/data/api_client.dart';

class AnimatedLineChart extends StatelessWidget {
  final List<MetricSnapshot> data;
  final double Function(MetricSnapshot) valueMapper;
  final ThresholdConfig thresholds;
  final String title;
  final double maxY;

  const AnimatedLineChart({
    super.key,
    required this.data,
    required this.valueMapper,
    required this.thresholds,
    required this.title,
    this.maxY = 100.0,
  });

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) {
      return const SizedBox(
        height: 150, 
        child: Center(
          child: Text("NO DATA", style: TextStyle(color: Colors.white24, fontWeight: FontWeight.bold, letterSpacing: 2))
        )
      );
    }

    final double latestValue = valueMapper(data.last);
    final Color glowColor = thresholds.getColor(latestValue);

    final spots = data.asMap().entries.map((e) {
      return FlSpot(e.key.toDouble(), valueMapper(e.value));
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: TextStyle(
                color: Colors.white.withOpacity(0.7),
                fontSize: 12,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.2,
              ),
            ),
            Text(
              '${latestValue.toStringAsFixed(1)}',
              style: TextStyle(
                color: glowColor,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 120,
          child: LineChart(
            LineChartData(
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                horizontalInterval: maxY > 0 ? maxY / 4 : 25,
                getDrawingHorizontalLine: (value) {
                  return FlLine(
                    color: Colors.white.withOpacity(0.05),
                    strokeWidth: 1,
                  );
                },
              ),
              lineTouchData: LineTouchData(
                touchTooltipData: LineTouchTooltipData(
                  getTooltipItems: (touchedSpots) {
                    return touchedSpots.map((spot) {
                      return LineTooltipItem(
                        '${spot.y.toStringAsFixed(1)}',
                        const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      );
                    }).toList();
                  },
                ),
                handleBuiltInTouches: true,
              ),
              titlesData: const FlTitlesData(show: false),
              borderData: FlBorderData(show: false),
              minX: 0,
              maxX: (data.length - 1).toDouble().clamp(1.0, double.infinity),
              minY: 0,
              maxY: maxY == 0 ? 100 : maxY,
              lineBarsData: [
                LineChartBarData(
                  spots: spots,
                  isCurved: true,
                  curveSmoothness: 0.35,
                  color: glowColor,
                  barWidth: 3,
                  isStrokeCapRound: true,
                  dotData: const FlDotData(show: false),
                  belowBarData: BarAreaData(
                    show: true,
                    gradient: LinearGradient(
                      colors: [
                        glowColor.withOpacity(0.3),
                        glowColor.withOpacity(0.0),
                      ],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                  shadow: Shadow(
                    color: glowColor,
                    blurRadius: 10,
                  )
                ),
              ],
            ),
            duration: const Duration(milliseconds: 0),
          ),
        ),
      ],
    );
  }
}
