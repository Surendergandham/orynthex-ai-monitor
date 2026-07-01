import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:orynthex_monitor/core/theme.dart';
import 'package:orynthex_monitor/providers/dashboard_provider.dart';
import 'package:orynthex_monitor/providers/live_metrics_provider.dart';
import 'package:orynthex_monitor/ui/widgets/metric_card.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summaryAsync = ref.watch(dashboardSummaryProvider);
    final liveMetricsAsync = ref.watch(liveMetricsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Orynthex',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: Center(
              child: summaryAsync.when(
                data: (summary) => _buildStatusIndicator(summary.status == 'online'),
                loading: () => const SizedBox(
                  width: 20, 
                  height: 20, 
                  child: CircularProgressIndicator(strokeWidth: 2)
                ),
                error: (err, stack) => _buildStatusIndicator(false),
              ),
            ),
          )
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(dashboardSummaryProvider);
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'SYSTEM METRICS',
                style: TextStyle(
                  color: Colors.white54,
                  fontSize: 14,
                  letterSpacing: 2,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),
              liveMetricsAsync.when(
                data: (metrics) {
                  if (metrics.latest == null) {
                    return const Center(child: Padding(padding: EdgeInsets.all(32.0), child: CircularProgressIndicator()));
                  }
                  final latest = metrics.latest!;
                  return GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    childAspectRatio: 1.2,
                    children: [
                      MetricCard(
                        title: 'CPU',
                        value: '${latest.cpuPercent.toStringAsFixed(1)}%',
                        glowColor: AppTheme.blue,
                        icon: const Icon(Icons.memory, color: AppTheme.blue, size: 16),
                        subtitle: 'Overall Usage',
                      ),
                      MetricCard(
                        title: 'RAM',
                        value: '${latest.ramUsedGb.toStringAsFixed(1)} / ${latest.ramTotalGb.toStringAsFixed(0)} GB (${latest.ramPercent.toStringAsFixed(0)}%)',
                        glowColor: AppTheme.cyan,
                        icon: const Icon(Icons.storage, color: AppTheme.cyan, size: 16),
                        subtitle: 'Memory Pressure',
                      ),
                      MetricCard(
                        title: 'GPU',
                        value: '${latest.gpuPercent.toStringAsFixed(1)}%',
                        glowColor: AppTheme.purple,
                        icon: const Icon(Icons.developer_board, color: AppTheme.purple, size: 16),
                        subtitle: 'NVIDIA Stats',
                      ),
                      MetricCard(
                        title: 'VRAM',
                        value: '${latest.vramUsedGb.toStringAsFixed(1)} / ${latest.vramTotalGb.toStringAsFixed(0)} GB (${latest.vramPercent.toStringAsFixed(0)}%)',
                        glowColor: AppTheme.orange,
                        icon: const Icon(Icons.sd_card, color: AppTheme.orange, size: 16),
                        subtitle: 'Video Memory',
                      ),
                      MetricCard(
                        title: 'TEMP',
                        value: '${latest.temperature.toStringAsFixed(0)}°C',
                        glowColor: latest.temperature > 80 ? AppTheme.red : AppTheme.green,
                        icon: const Icon(Icons.thermostat, color: AppTheme.green, size: 16),
                      ),
                      MetricCard(
                        title: 'POWER',
                        value: '${latest.powerDrawWatts.toStringAsFixed(0)}W',
                        glowColor: AppTheme.red,
                        icon: const Icon(Icons.electric_bolt, color: AppTheme.red, size: 16),
                      ),
                    ],
                  );
                },
                loading: () => const Center(
                  child: Padding(
                    padding: EdgeInsets.all(32.0),
                    child: CircularProgressIndicator(),
                  )
                ),
                error: (error, stackTrace) => Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32.0),
                    child: Text('Live metrics unavailable\nIs the backend running?', 
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppTheme.red.withOpacity(0.8))
                    ),
                  ),
                ),
              ),
              
              const SizedBox(height: 32),
              
              const Text(
                'INFRASTRUCTURE',
                style: TextStyle(
                  color: Colors.white54,
                  fontSize: 14,
                  letterSpacing: 2,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),
              
              summaryAsync.when(
                data: (summary) => GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                  childAspectRatio: 1.2,
                  children: [
                    MetricCard(
                      title: 'DEVICES',
                      value: '${summary.totalDevices}',
                      glowColor: AppTheme.cyan,
                      icon: const Icon(Icons.devices, color: AppTheme.cyan, size: 16),
                      subtitle: 'Connected Clients',
                    ),
                    MetricCard(
                      title: 'REQUESTS',
                      value: '${summary.totalRequests}',
                      glowColor: AppTheme.blue,
                      icon: const Icon(Icons.api, color: AppTheme.blue, size: 16),
                      subtitle: 'Total Logs',
                    ),
                  ],
                ),
                loading: () => const SizedBox.shrink(),
                error: (e, s) => const SizedBox.shrink(),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusIndicator(bool isOnline) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: (isOnline ? AppTheme.green : AppTheme.red).withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: (isOnline ? AppTheme.green : AppTheme.red).withOpacity(0.5),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: isOnline ? AppTheme.green : AppTheme.red,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: (isOnline ? AppTheme.green : AppTheme.red).withOpacity(0.5),
                  blurRadius: 4,
                  spreadRadius: 1,
                )
              ]
            ),
          ),
          const SizedBox(width: 8),
          Text(
            isOnline ? 'ONLINE' : 'OFFLINE',
            style: TextStyle(
              color: isOnline ? AppTheme.green : AppTheme.red,
              fontSize: 10,
              fontWeight: FontWeight.bold,
              letterSpacing: 1,
            ),
          ),
        ],
      ),
    );
  }
}
