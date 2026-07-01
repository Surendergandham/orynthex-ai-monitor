import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:orynthex_monitor/core/theme.dart';
import 'package:orynthex_monitor/data/device_repository.dart';
import 'package:orynthex_monitor/ui/widgets/glass_card.dart';

class DeviceDetailsScreen extends ConsumerWidget {
  final int deviceId;

  const DeviceDetailsScreen({super.key, required this.deviceId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detailsAsync = ref.watch(deviceDetailsProvider(deviceId));

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Device Details'),
        backgroundColor: Colors.transparent,
      ),
      body: detailsAsync.when(
        data: (details) {
          return CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      GlassCard(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(details.deviceName, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: details.isOnline ? AppTheme.green.withOpacity(0.2) : AppTheme.red.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(details.isOnline ? 'ONLINE' : 'OFFLINE', style: TextStyle(color: details.isOnline ? AppTheme.green : AppTheme.red, fontSize: 10, fontWeight: FontWeight.bold)),
                                )
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text('${details.operatingSystem} • ${details.ipAddress}', style: const TextStyle(color: Colors.white54)),
                            const SizedBox(height: 24),
                            Row(
                              children: [
                                Expanded(child: _buildStat('TOTAL REQ', '${details.totalRequests}', AppTheme.blue)),
                                Expanded(child: _buildStat('TOKENS', '${(details.totalTokensGenerated / 1000).toStringAsFixed(1)}k', AppTheme.purple)),
                              ],
                            )
                          ],
                        ),
                      ),
                      const SizedBox(height: 32),
                      const Text('APPLICATIONS', style: TextStyle(color: Colors.white54, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 2)),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 8, runSpacing: 8,
                        children: details.sourceApps.map((app) => Chip(
                          label: Text(app, style: const TextStyle(color: Colors.white)),
                          backgroundColor: Colors.white.withOpacity(0.05),
                          side: BorderSide(color: Colors.white.withOpacity(0.1)),
                        )).toList(),
                      ),
                      const SizedBox(height: 32),
                      const Text('TOP MODELS', style: TextStyle(color: Colors.white54, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 2)),
                      const SizedBox(height: 16),
                      ...details.topModels.map((m) => Padding(
                        padding: const EdgeInsets.only(bottom: 8.0),
                        child: GlassCard(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(m['model_name'], style: const TextStyle(color: Colors.white)),
                              Text('${m['requests']} req', style: const TextStyle(color: Colors.white54)),
                            ],
                          ),
                        ),
                      )),
                      const SizedBox(height: 32),
                      const Text('LATEST REQUESTS', style: TextStyle(color: Colors.white54, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 2)),
                      const SizedBox(height: 16),
                      ...details.latestRequests.map((r) => _buildTimelineItem(r)),
                    ],
                  ),
                ),
              )
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => Center(child: Text('Error: $e', style: const TextStyle(color: AppTheme.red))),
      ),
    );
  }

  Widget _buildStat(String label, String value, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.white54, fontSize: 10, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text(value, style: TextStyle(color: color, fontSize: 24, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildTimelineItem(Map<String, dynamic> req) {
    final timeStr = req['timestamp'] != null ? req['timestamp'].split('T')[1].substring(0, 5) : '00:00';
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 50,
            child: Text(timeStr, style: const TextStyle(color: Colors.white54, fontWeight: FontWeight.bold)),
          ),
          Container(
            width: 2, height: 40,
            color: Colors.white10,
            margin: const EdgeInsets.only(right: 16, top: 4),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RichText(
                  text: TextSpan(
                    style: const TextStyle(fontSize: 14, color: Colors.white),
                    children: [
                      TextSpan(text: req['source_app'], style: const TextStyle(fontWeight: FontWeight.bold)),
                      const TextSpan(text: ' → ', style: TextStyle(color: Colors.white54)),
                      TextSpan(text: req['model_name'], style: const TextStyle(color: AppTheme.blue)),
                    ]
                  )
                ),
                const SizedBox(height: 4),
                Text('${req['total_tokens']} tokens in ${req['duration_ms']?.toStringAsFixed(0) ?? 'N/A'}ms', style: const TextStyle(fontSize: 12, color: Colors.white38)),
              ],
            ),
          )
        ],
      ),
    );
  }
}
