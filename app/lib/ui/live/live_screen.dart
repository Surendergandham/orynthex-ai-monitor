import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:orynthex_monitor/core/theme.dart';
import 'package:orynthex_monitor/providers/live_metrics_provider.dart';
import 'package:orynthex_monitor/ui/widgets/glass_card.dart';
import 'package:orynthex_monitor/ui/widgets/animated_line_chart.dart';
import 'package:orynthex_monitor/ui/widgets/metric_card.dart';
import 'package:orynthex_monitor/core/threshold_config.dart';

class LiveScreen extends ConsumerWidget {
  const LiveScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final liveMetricsAsync = ref.watch(liveMetricsProvider);

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Mission Control', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
      ),
      body: liveMetricsAsync.when(
        data: (history) {
          if (history.realtimeBuffer.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          final latest = history.latest!;

          return SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.only(left: 16, right: 16, bottom: 100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Server Hero Card
                GlassCard(
                  glowColor: AppTheme.green,
                  padding: const EdgeInsets.all(24),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppTheme.green.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.dns, color: AppTheme.green, size: 32),
                      ),
                      const SizedBox(width: 16),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Desktop AI Rig', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Container(
                                width: 8, height: 8,
                                decoration: const BoxDecoration(
                                  color: AppTheme.green, 
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(color: AppTheme.green, blurRadius: 4, spreadRadius: 1)
                                  ]
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Text('ONLINE', style: TextStyle(fontSize: 10, color: AppTheme.green, fontWeight: FontWeight.bold, letterSpacing: 1)),
                              const SizedBox(width: 12),
                              const Text('Uptime: 24d 12h', style: TextStyle(fontSize: 10, color: Colors.white54)),
                            ],
                          )
                        ],
                      )
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Top Gauges
                Row(
                  children: [
                    Expanded(child: MetricCard(title: 'CPU', value: '${latest.cpuPercent.toStringAsFixed(0)}%', glowColor: AppTheme.blue, icon: const Icon(Icons.memory, color: AppTheme.blue, size: 16))),
                    const SizedBox(width: 16),
                    Expanded(child: MetricCard(title: 'RAM', value: '${latest.ramUsedGb.toStringAsFixed(1)} / ${latest.ramTotalGb.toStringAsFixed(0)} GB (${latest.ramPercent.toStringAsFixed(0)}%)', glowColor: AppTheme.cyan, icon: const Icon(Icons.storage, color: AppTheme.cyan, size: 16))),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(child: MetricCard(title: 'GPU', value: '${latest.gpuPercent.toStringAsFixed(0)}%', glowColor: AppTheme.purple, icon: const Icon(Icons.developer_board, color: AppTheme.purple, size: 16))),
                    const SizedBox(width: 16),
                    Expanded(child: MetricCard(title: 'VRAM', value: '${latest.vramUsedGb.toStringAsFixed(1)} / ${latest.vramTotalGb.toStringAsFixed(0)} GB (${latest.vramPercent.toStringAsFixed(0)}%)', glowColor: AppTheme.orange, icon: const Icon(Icons.sd_card, color: AppTheme.orange, size: 16))),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(child: MetricCard(title: 'POWER', value: '${latest.powerDrawWatts.toStringAsFixed(0)}W', glowColor: AppTheme.red, icon: const Icon(Icons.electric_bolt, color: AppTheme.red, size: 16))),
                    const SizedBox(width: 16),
                    Expanded(child: MetricCard(title: 'NETWORK', value: '${latest.networkRxKbps.toStringAsFixed(0)} ↓  ${latest.networkTxKbps.toStringAsFixed(0)} ↑ KB/s', glowColor: AppTheme.green, icon: const Icon(Icons.wifi, color: AppTheme.green, size: 16))),
                  ],
                ),
                
                const SizedBox(height: 32),
                const Text('REAL-TIME TELEMETRY', style: TextStyle(color: Colors.white54, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 2)),
                const SizedBox(height: 16),

                // Charts
                GlassCard(
                  glowColor: AppTheme.blue,
                  child: AnimatedLineChart(
                    title: 'CPU USAGE',
                    data: history.realtimeBuffer,
                    valueMapper: (m) => m.cpuPercent,
                    thresholds: ThresholdConfig.cpu,
                  ),
                ),
                const SizedBox(height: 16),
                GlassCard(
                  glowColor: AppTheme.cyan,
                  child: AnimatedLineChart(
                    title: 'RAM USAGE',
                    data: history.realtimeBuffer,
                    valueMapper: (m) => m.ramPercent,
                    thresholds: ThresholdConfig.ram,
                  ),
                ),
                const SizedBox(height: 16),
                GlassCard(
                  glowColor: AppTheme.purple,
                  child: AnimatedLineChart(
                    title: 'GPU USAGE',
                    data: history.realtimeBuffer,
                    valueMapper: (m) => m.gpuPercent,
                    thresholds: ThresholdConfig.gpu,
                  ),
                ),
                const SizedBox(height: 16),
                GlassCard(
                  glowColor: AppTheme.orange,
                  child: AnimatedLineChart(
                    title: 'VRAM USAGE',
                    data: history.realtimeBuffer,
                    valueMapper: (m) => m.vramPercent,
                    thresholds: ThresholdConfig.vram,
                  ),
                ),
                const SizedBox(height: 16),
                GlassCard(
                  glowColor: AppTheme.red,
                  child: AnimatedLineChart(
                    title: 'POWER DRAW (W)',
                    data: history.realtimeBuffer,
                    valueMapper: (m) => m.powerDrawWatts,
                    thresholds: ThresholdConfig.power,
                    maxY: 400, // typical RTX card max power
                  ),
                ),
                const SizedBox(height: 16),
                GlassCard(
                  glowColor: AppTheme.green,
                  child: AnimatedLineChart(
                    title: 'NETWORK RX (KB/s)',
                    data: history.realtimeBuffer,
                    valueMapper: (m) => m.networkRxKbps,
                    thresholds: ThresholdConfig.cpu, // fallback colors
                    maxY: 10000, 
                  ),
                ),
                const SizedBox(height: 16),
                GlassCard(
                  glowColor: AppTheme.cyan,
                  child: AnimatedLineChart(
                    title: 'NETWORK TX (KB/s)',
                    data: history.realtimeBuffer,
                    valueMapper: (m) => m.networkTxKbps,
                    thresholds: ThresholdConfig.cpu, // fallback colors
                    maxY: 10000, 
                  ),
                ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => Center(child: Text('Connection Error: $e\nMake sure FastAPI is running on 127.0.0.1:8000', textAlign: TextAlign.center, style: const TextStyle(color: AppTheme.red))),
      ),
    );
  }
}
