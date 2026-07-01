import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:orynthex_monitor/core/theme.dart';
import 'package:orynthex_monitor/data/settings_repository.dart';
import 'package:orynthex_monitor/providers/connection_provider.dart';
import 'package:orynthex_monitor/ui/widgets/glass_card.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsAsync = ref.watch(settingsNotifierProvider);
    final conn = ref.watch(connectionProvider);
    final tester = ref.read(connectionTesterProvider);

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Settings', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.5)),
        backgroundColor: Colors.transparent,
      ),
      body: settingsAsync.when(
        data: (settings) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildSectionTitle('AI SERVER CONNECTION'),
              GlassCard(
                child: Column(
                  children: [
                    _buildTextField(context, ref, 'Server Name', conn.serverName, (v) => conn.copyWith(serverName: v), isConn: true),
                    const Divider(color: Colors.white10, height: 1),
                    _buildTextField(context, ref, 'Tailscale IP', conn.tailscaleIp, (v) => conn.copyWith(tailscaleIp: v), isConn: true),
                    const Divider(color: Colors.white10, height: 1),
                    _buildTextField(context, ref, 'Backend Port', conn.backendPort, (v) => conn.copyWith(backendPort: v), isConn: true),
                    const Divider(color: Colors.white10, height: 1),
                    _buildTextField(context, ref, 'Ollama Port', conn.ollamaPort, (v) => conn.copyWith(ollamaPort: v), isConn: true),
                    const Divider(color: Colors.white10, height: 1),
                    _buildReadOnlyField('Backend URL', conn.backendUrl),
                    const Divider(color: Colors.white10, height: 1),
                    _buildReadOnlyField('Ollama URL', conn.ollamaUrl),
                    const Divider(color: Colors.white10, height: 1),
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.blue, foregroundColor: Colors.black),
                              onPressed: () async {
                                final ok = await tester.pingBackend();
                                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(ok ? '🟢 Backend Connected' : '🔴 Backend Offline')));
                              },
                              child: const Text('Test Backend'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.blue, foregroundColor: Colors.black),
                              onPressed: () async {
                                final ok = await tester.pingOllama();
                                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(ok ? '🟢 Ollama Connected' : '🔴 Ollama Offline')));
                              },
                              child: const Text('Test Ollama'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              _buildSectionTitle('GENERAL'),
              GlassCard(
                child: Column(
                  children: [
                    _buildTextField(context, ref, 'Server Name', settings.serverName, (v) => settings.copyWith(serverName: v)),
                    const Divider(color: Colors.white10, height: 1),
                    _buildSwitch(context, ref, settings, 'Enable Mock Mode', settings.enableMockMode, (v) => settings.copyWith(enableMockMode: v)),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              _buildSectionTitle('THRESHOLDS & NOTIFICATIONS'),
              GlassCard(
                child: Column(
                  children: [
                    _buildNumberField(context, ref, settings, 'CPU Threshold (%)', settings.cpuThreshold, (v) => settings.copyWith(cpuThreshold: v)),
                    const Divider(color: Colors.white10, height: 1),
                    _buildNumberField(context, ref, settings, 'RAM Threshold (%)', settings.ramThreshold, (v) => settings.copyWith(ramThreshold: v)),
                    const Divider(color: Colors.white10, height: 1),
                    _buildSwitch(context, ref, settings, 'Notify on Server Offline', settings.notifyServerOffline, (v) => settings.copyWith(notifyServerOffline: v)),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              
              _buildSectionTitle('POWER & COSTS'),
              GlassCard(
                child: Column(
                  children: [
                    _buildTextField(context, ref, 'Currency', settings.currency, (v) => settings.copyWith(currency: v)),
                    const Divider(color: Colors.white10, height: 1),
                    _buildNumberField(context, ref, settings, 'Cost per kWh', settings.costPerKwh, (v) => settings.copyWith(costPerKwh: v)),
                    const Divider(color: Colors.white10, height: 1),
                    _buildNumberField(context, ref, settings, 'Base Power (Watts)', settings.defaultPowerDraw, (v) => settings.copyWith(defaultPowerDraw: v)),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              _buildSectionTitle('DEVELOPER'),
              GlassCard(
                child: Column(
                  children: [
                    _buildSwitch(context, ref, settings, 'Enable Server Actions', settings.devEnableServerActions, (v) => settings.copyWith(devEnableServerActions: v)),
                    const Divider(color: Colors.white10, height: 1),
                    _buildSwitch(context, ref, settings, 'Enable Debug Logs', settings.devEnableDebugLogs, (v) => settings.copyWith(devEnableDebugLogs: v)),
                  ],
                ),
              ),
              const SizedBox(height: 48),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => Center(child: Text('Error: $e')),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 16.0, bottom: 8.0),
      child: Text(
        title,
        style: const TextStyle(color: Colors.white54, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.5),
      ),
    );
  }

  Widget _buildSwitch(BuildContext context, WidgetRef ref, AppSettings current, String title, bool value, AppSettings Function(bool) updater) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: const TextStyle(color: Colors.white, fontSize: 16)),
          Switch(
            value: value,
            activeColor: AppTheme.blue,
            onChanged: (v) {
              ref.read(settingsNotifierProvider.notifier).updateSetting(updater(v));
            },
          ),
        ],
      ),
    );
  }

  Widget _buildTextField(BuildContext context, WidgetRef ref, String title, String value, dynamic Function(String) updater, {bool isConn = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: const TextStyle(color: Colors.white, fontSize: 16)),
          const SizedBox(width: 16),
          Expanded(
            child: TextField(
              controller: TextEditingController(text: value),
              textAlign: TextAlign.right,
              style: const TextStyle(color: Colors.white54, fontSize: 16),
              decoration: const InputDecoration(border: InputBorder.none, isDense: true, contentPadding: EdgeInsets.zero),
              onSubmitted: (v) {
                if (isConn) {
                  ref.read(connectionProvider.notifier).updateSettings(updater(v));
                } else {
                  ref.read(settingsNotifierProvider.notifier).updateSetting(updater(v));
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReadOnlyField(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: const TextStyle(color: Colors.white, fontSize: 16)),
          const SizedBox(width: 16),
          Expanded(
            child: Text(value, textAlign: TextAlign.right, style: const TextStyle(color: AppTheme.blue, fontSize: 14)),
          ),
        ],
      ),
    );
  }
  
  Widget _buildNumberField(BuildContext context, WidgetRef ref, AppSettings current, String title, double value, AppSettings Function(double) updater) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: const TextStyle(color: Colors.white, fontSize: 16)),
          const SizedBox(width: 16),
          Expanded(
            child: TextField(
              controller: TextEditingController(text: value.toString()),
              textAlign: TextAlign.right,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              style: const TextStyle(color: Colors.white54, fontSize: 16),
              decoration: const InputDecoration(border: InputBorder.none, isDense: true, contentPadding: EdgeInsets.zero),
              onSubmitted: (v) {
                final d = double.tryParse(v);
                if (d != null) {
                  ref.read(settingsNotifierProvider.notifier).updateSetting(updater(d));
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}
