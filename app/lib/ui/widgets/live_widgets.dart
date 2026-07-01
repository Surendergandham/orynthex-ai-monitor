import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:orynthex_monitor/core/threshold_config.dart';

class MetricSparkline extends StatelessWidget {
  final List<double> values;
  final ThresholdConfig thresholds;
  
  const MetricSparkline({
    super.key, 
    required this.values,
    required this.thresholds,
  });

  @override
  Widget build(BuildContext context) {
    if (values.isEmpty) return const SizedBox();
    final latestValue = values.last;
    final color = thresholds.getColor(latestValue);
    
    return SizedBox(
      height: 30,
      width: 60,
      child: LineChart(
        LineChartData(
          gridData: const FlGridData(show: false),
          titlesData: const FlTitlesData(show: false),
          borderData: FlBorderData(show: false),
          lineTouchData: const LineTouchData(enabled: false),
          minX: 0,
          maxX: (values.length - 1).toDouble().clamp(1.0, double.infinity),
          minY: values.isEmpty ? 0 : values.reduce((a, b) => a < b ? a : b) * 0.9,
          maxY: values.isEmpty ? 100 : values.reduce((a, b) => a > b ? a : b) * 1.1,
          lineBarsData: [
            LineChartBarData(
              spots: values.asMap().entries.map((e) => FlSpot(e.key.toDouble(), e.value)).toList(),
              isCurved: true,
              curveSmoothness: 0.35,
              color: color,
              barWidth: 2,
              dotData: const FlDotData(show: false),
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  colors: [color.withOpacity(0.3), color.withOpacity(0.0)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ],
        ),
        duration: const Duration(milliseconds: 0),
      ),
    );
  }
}

class ServerHeartbeat extends StatelessWidget {
  final int secondsSinceLastUpdate;
  
  const ServerHeartbeat({super.key, required this.secondsSinceLastUpdate});
  
  @override
  Widget build(BuildContext context) {
    return Text(
      secondsSinceLastUpdate == 0 ? 'Live' : 'Last update: ${secondsSinceLastUpdate}s ago',
      style: const TextStyle(fontSize: 10, color: Colors.white54),
    );
  }
}
