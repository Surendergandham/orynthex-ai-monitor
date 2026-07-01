import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:orynthex_monitor/core/theme.dart';
import 'package:orynthex_monitor/providers/health_provider.dart';

class HealthStatusIndicator extends ConsumerWidget {
  const HealthStatusIndicator({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final healthState = ref.watch(healthProvider);

    Color statusColor;
    String statusText;

    if (healthState.overallStatus == 'checking') {
      statusColor = Colors.grey;
      statusText = 'CHECKING...';
    } else if (healthState.overallStatus == 'healthy') {
      statusColor = AppTheme.green;
      statusText = 'HEALTHY';
    } else if (healthState.overallStatus == 'degraded') {
      statusColor = AppTheme.orange; // Assuming AppTheme.orange is available
      statusText = 'DEGRADED';
    } else {
      statusColor = AppTheme.red;
      statusText = 'OFFLINE';
    }

    return GestureDetector(
      onTap: () => _showHealthDetails(context, healthState),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: statusColor.withOpacity(0.2),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: statusColor.withOpacity(0.5),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: statusColor,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: statusColor.withOpacity(0.5),
                    blurRadius: 4,
                    spreadRadius: 1,
                  )
                ]
              ),
            ),
            const SizedBox(width: 8),
            Text(
              statusText,
              style: TextStyle(
                color: statusColor,
                fontSize: 10,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showHealthDetails(BuildContext context, SystemHealthState state) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppTheme.cardColor,
          title: const Text('Server Health', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDetailRow('FastAPI', state.health.backend ? AppTheme.green : AppTheme.red),
              const SizedBox(height: 12),
              _buildDetailRow('Ollama', state.health.ollama ? AppTheme.green : AppTheme.red),
              const SizedBox(height: 12),
              _buildDetailRow('WebSocket', state.websocketConnected ? AppTheme.green : AppTheme.red),
              const SizedBox(height: 24),
              Text(
                state.lastChecked != null 
                  ? 'Last checked: ${state.lastChecked!.hour.toString().padLeft(2, '0')}:${state.lastChecked!.minute.toString().padLeft(2, '0')}:${state.lastChecked!.second.toString().padLeft(2, '0')}'
                  : 'Last checked: never',
                style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 12),
              )
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close', style: TextStyle(color: AppTheme.blue)),
            )
          ],
        );
      }
    );
  }

  Widget _buildDetailRow(String label, Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: Colors.white)),
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.5),
                blurRadius: 4,
                spreadRadius: 1,
              )
            ]
          ),
        ),
      ],
    );
  }
}
