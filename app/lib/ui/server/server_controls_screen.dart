import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:orynthex_monitor/core/theme.dart';
import 'package:orynthex_monitor/data/server_controls_repository.dart';
import 'package:orynthex_monitor/ui/widgets/glass_card.dart';

final serverStatusProvider = FutureProvider((ref) async {
  return ref.watch(serverControlsRepositoryProvider).getStatus();
});

class ServerControlsScreen extends ConsumerWidget {
  const ServerControlsScreen({super.key});

  void _executeAction(BuildContext context, String actionName, Future<String> Function() action) async {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Executing $actionName...'), backgroundColor: AppTheme.blue));
    try {
      final msg = await action();
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: AppTheme.green));
    } catch (e) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e'), backgroundColor: AppTheme.red));
    }
  }

  void _confirmDangerAction(BuildContext context, String actionName, Future<String> Function() action) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.cardColor,
        title: Text('Confirm $actionName', style: const TextStyle(color: AppTheme.red)),
        content: const Text('Are you sure? This is a dangerous action.', style: TextStyle(color: Colors.white)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('CANCEL', style: TextStyle(color: Colors.white54))),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              _executeAction(context, actionName, action);
            },
            child: const Text('CONFIRM', style: TextStyle(color: AppTheme.red, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statusAsync = ref.watch(serverStatusProvider);
    final repo = ref.read(serverControlsRepositoryProvider);

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Server Controls', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.5)),
        backgroundColor: Colors.transparent,
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: () => ref.refresh(serverStatusProvider)),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Hero Status
          statusAsync.when(
            data: (status) => GlassCard(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(width: 12, height: 12, decoration: BoxDecoration(color: status.status == 'online' ? AppTheme.green : AppTheme.red, shape: BoxShape.circle)),
                          const SizedBox(width: 12),
                          Text(status.status.toUpperCase(), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 2)),
                        ],
                      ),
                      Text('UPTIME: ${status.uptime}', style: const TextStyle(color: Colors.white54, fontFamily: 'monospace')),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildMiniStat('CPU', '${status.cpuPercent.toStringAsFixed(0)}%'),
                      _buildMiniStat('RAM', '${status.ramPercent.toStringAsFixed(0)}%'),
                      _buildMiniStat('REQ', '${status.activeRequests}'),
                    ],
                  ),
                ],
              ),
            ),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, s) => const Text('Error loading status'),
          ),
          const SizedBox(height: 32),

          const Text('QUICK ACTIONS', style: TextStyle(color: Colors.white54, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _buildActionBtn(context, 'Restart\nOllama', Icons.memory, () => _executeAction(context, 'Restart Ollama', repo.restartOllama))),
              const SizedBox(width: 16),
              Expanded(child: _buildActionBtn(context, 'Restart\nBackend', Icons.api, () => _executeAction(context, 'Restart Backend', repo.restartBackend))),
            ],
          ),
          const SizedBox(height: 32),

          const Text('MODELS', style: TextStyle(color: Colors.white54, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _buildActionBtn(context, 'Pull\nModel', Icons.cloud_download, () => _executeAction(context, 'Pull Model', () => repo.pullModel('llama3')))),
              const SizedBox(width: 16),
              Expanded(child: _buildActionBtn(context, 'Preload\nModel', Icons.bolt, () => _executeAction(context, 'Preload Model', () => repo.preloadModel('llama3')))),
              const SizedBox(width: 16),
              Expanded(child: _buildActionBtn(context, 'Unload\nModel', Icons.eject, () => _executeAction(context, 'Unload Model', () => repo.unloadModel('llama3')))),
            ],
          ),
          const SizedBox(height: 32),

          const Text('DANGER ZONE', style: TextStyle(color: AppTheme.red, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildDangerBtn(context, 'Restart\nServer', Icons.restart_alt, () => _confirmDangerAction(context, 'Restart Server', repo.restartServer)),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildDangerBtn(context, 'Shutdown\nServer', Icons.power_settings_new, () => _confirmDangerAction(context, 'Shutdown Server', repo.shutdownServer)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMiniStat(String label, String val) {
    return Column(
      children: [
        Text(val, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold, fontFamily: 'monospace')),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(color: Colors.white54, fontSize: 10, letterSpacing: 1)),
      ],
    );
  }

  Widget _buildActionBtn(BuildContext context, String label, IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: GlassCard(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Column(
          children: [
            Icon(icon, color: AppTheme.blue, size: 28),
            const SizedBox(height: 12),
            Text(label, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
  
  Widget _buildDangerBtn(BuildContext context, String label, IconData icon, VoidCallback onLongPress) {
    return InkWell(
      onLongPress: onLongPress,
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Long press to execute dangerous actions'), duration: Duration(seconds: 1)));
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: AppTheme.red.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.red.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, color: AppTheme.red, size: 28),
            const SizedBox(height: 12),
            Text(label, textAlign: TextAlign.center, style: const TextStyle(color: AppTheme.red, fontSize: 12, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}
