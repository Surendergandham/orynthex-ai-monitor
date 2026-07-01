import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:orynthex_monitor/core/theme.dart';
import 'package:orynthex_monitor/providers/dashboard_provider.dart';
import 'package:orynthex_monitor/providers/live_metrics_provider.dart';
import 'package:orynthex_monitor/providers/connection_provider.dart';
import 'package:orynthex_monitor/ui/widgets/health_status_indicator.dart';
import 'package:orynthex_monitor/ui/widgets/metric_card.dart';
import 'package:orynthex_monitor/data/api_client.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summaryAsync = ref.watch(dashboardSummaryProvider);
    final liveMetricsAsync = ref.watch(liveMetricsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              ref.watch(connectionProvider).serverName.isEmpty ? 'AI Server' : ref.watch(connectionProvider).serverName,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
                fontSize: 18,
              ),
            ),
            Text(
              'Orynthex Monitor',
              style: TextStyle(
                color: Colors.white.withOpacity(0.5),
                fontSize: 12,
                letterSpacing: 1,
              ),
            ),
          ],
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16.0),
            child: Center(
              child: HealthStatusIndicator(),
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
                    GestureDetector(
                      onTap: () => _showActiveClientsSheet(context, summary.activeClientsList),
                      child: MetricCard(
                        title: 'ACTIVE AI CLIENTS',
                        value: '${summary.activeClientsCount}',
                        glowColor: AppTheme.cyan,
                        icon: const Icon(Icons.devices, color: AppTheme.cyan, size: 16),
                        subtitle: 'Last 5 Minutes',
                      ),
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

  void _showActiveClientsSheet(BuildContext context, List<ActiveClient> clients) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        if (clients.isEmpty) {
          return const Padding(
            padding: EdgeInsets.all(32.0),
            child: Text(
              'No active clients.',
              style: TextStyle(color: Colors.white54, fontSize: 16),
              textAlign: TextAlign.center,
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: clients.length + 1,
          itemBuilder: (ctx, idx) {
            if (idx == 0) {
              return const Padding(
                padding: EdgeInsets.only(bottom: 16.0, top: 8.0),
                child: Text(
                  'ACTIVE AI CLIENTS',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                  ),
                ),
              );
            }
            final c = clients[idx - 1];
            final now = DateTime.now();
            final diff = now.difference(c.lastSeen.toLocal());
            final timeStr = diff.inSeconds < 60 ? '${diff.inSeconds}s ago' : '${diff.inMinutes}m ago';

            return ListTile(
              leading: Icon(
                c.platform.toLowerCase().contains('ios') || c.platform.toLowerCase().contains('iphone')
                    ? Icons.phone_iphone
                    : (c.platform.toLowerCase().contains('mac') ? Icons.laptop_mac : Icons.device_unknown),
                color: AppTheme.cyan,
              ),
              title: Text('${c.appName} · ${c.deviceName}', style: const TextStyle(color: Colors.white)),
              subtitle: Text(
                'Model: ${c.currentModel} • Seen: $timeStr',
                style: const TextStyle(color: Colors.white54),
              ),
            );
          },
        );
      },
    );
  }
}
