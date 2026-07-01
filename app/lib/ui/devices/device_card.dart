import 'package:flutter/material.dart';
import 'package:orynthex_monitor/core/theme.dart';
import 'package:orynthex_monitor/data/device_repository.dart';
import 'package:orynthex_monitor/ui/widgets/glass_card.dart';

class DeviceCard extends StatelessWidget {
  final DeviceInfo device;
  final VoidCallback onTap;

  const DeviceCard({super.key, required this.device, required this.onTap});

  IconData _getIcon() {
    switch (device.deviceType.toLowerCase()) {
      case 'laptop': return Icons.laptop_mac;
      case 'mobile': return Icons.phone_iphone;
      case 'server': return Icons.dns;
      default: return Icons.computer;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: GlassCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(_getIcon(), color: Colors.white70),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              device.deviceName,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          Container(
                            width: 8, height: 8,
                            decoration: BoxDecoration(
                              color: device.isOnline ? AppTheme.green : AppTheme.red,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: (device.isOnline ? AppTheme.green : AppTheme.red).withOpacity(0.5),
                                  blurRadius: 6,
                                  spreadRadius: 1,
                                )
                              ]
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${device.operatingSystem} • ${device.ipAddress}',
                        style: const TextStyle(fontSize: 12, color: Colors.white54),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Divider(color: Colors.white10, height: 1),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildStat('REQUESTS', device.totalRequests.toString()),
                _buildStat('TOKENS', '${(device.totalTokensGenerated / 1000).toStringAsFixed(1)}k'),
                _buildStat('FAVORITE', device.favoriteModel?.split(':').first ?? 'None'),
              ],
            ),
            if (device.sourceApps.isNotEmpty) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: device.sourceApps.map((app) {
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppTheme.blue.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: AppTheme.blue.withOpacity(0.3)),
                    ),
                    child: Text(app, style: const TextStyle(fontSize: 10, color: AppTheme.blue)),
                  );
                }).toList(),
              )
            ]
          ],
        ),
      ),
    );
  }

  Widget _buildStat(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 10, color: Colors.white38, fontWeight: FontWeight.bold)),
        const SizedBox(height: 2),
        Text(value, style: const TextStyle(fontSize: 14, color: Colors.white, fontWeight: FontWeight.bold)),
      ],
    );
  }
}
