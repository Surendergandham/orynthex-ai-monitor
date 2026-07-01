import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:orynthex_monitor/core/theme.dart';
import 'package:orynthex_monitor/ui/widgets/glass_card.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('More', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.5)),
        backgroundColor: Colors.transparent,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildMenuCard(
            context,
            title: 'Server Controls',
            subtitle: 'Restart, shutdown, and actions',
            icon: Icons.power_settings_new,
            route: '/more/server',
          ),
          const SizedBox(height: 16),
          _buildMenuCard(
            context,
            title: 'Network Topology',
            subtitle: 'Visualize cluster architecture',
            icon: Icons.hub,
            route: '/more/topology',
            isPremium: true,
          ),
          const SizedBox(height: 16),
          _buildMenuCard(
            context,
            title: 'Devices',
            subtitle: 'Manage connected clients and apps',
            icon: Icons.devices,
            route: '/more/devices',
          ),
          const SizedBox(height: 16),
          _buildMenuCard(
            context,
            title: 'System Logs',
            subtitle: 'View raw telemetry and event streams',
            icon: Icons.terminal,
            route: '/more/logs',
            isPremium: true,
          ),
          const SizedBox(height: 16),
          _buildMenuCard(
            context,
            title: 'Settings',
            subtitle: 'Configuration and pricing models',
            icon: Icons.settings,
            route: '/more/settings',
          ),
        ],
      ),
    );
  }

  Widget _buildMenuCard(BuildContext context, {required String title, required String subtitle, required IconData icon, required String route, bool isPremium = false}) {
    return InkWell(
      onTap: () => context.push(route),
      child: GlassCard(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Icon(icon, color: isPremium ? AppTheme.green : AppTheme.blue, size: 32),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(subtitle, style: const TextStyle(color: Colors.white54, fontSize: 13)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.white38),
          ],
        ),
      ),
    );
  }
}
