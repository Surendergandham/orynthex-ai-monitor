import 'package:flutter/material.dart';
import 'package:orynthex_monitor/core/theme.dart';

enum ThresholdLevel {
  normal,
  warning,
  critical,
}

class ThresholdConfig {
  final double warningThreshold;
  final double criticalThreshold;

  const ThresholdConfig({
    required this.warningThreshold,
    required this.criticalThreshold,
  });

  ThresholdLevel getLevel(double value) {
    if (value >= criticalThreshold) return ThresholdLevel.critical;
    if (value >= warningThreshold) return ThresholdLevel.warning;
    return ThresholdLevel.normal;
  }

  Color getColor(double value) {
    final level = getLevel(value);
    switch (level) {
      case ThresholdLevel.normal:
        return AppTheme.green;
      case ThresholdLevel.warning:
        return AppTheme.orange;
      case ThresholdLevel.critical:
        return AppTheme.red;
    }
  }

  // Predefined Thresholds based on user request
  static const ThresholdConfig cpu = ThresholdConfig(warningThreshold: 60.0, criticalThreshold: 85.0);
  static const ThresholdConfig ram = ThresholdConfig(warningThreshold: 70.0, criticalThreshold: 90.0);
  static const ThresholdConfig gpu = ThresholdConfig(warningThreshold: 80.0, criticalThreshold: 95.0);
  
  // Custom defaults for others
  static const ThresholdConfig vram = ThresholdConfig(warningThreshold: 80.0, criticalThreshold: 95.0);
  static const ThresholdConfig power = ThresholdConfig(warningThreshold: 300.0, criticalThreshold: 350.0);
  static const ThresholdConfig temperature = ThresholdConfig(warningThreshold: 75.0, criticalThreshold: 85.0);
}
