import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:orynthex_monitor/data/api_client.dart';
import 'package:orynthex_monitor/providers/dashboard_provider.dart';
import 'package:orynthex_monitor/providers/live_metrics_provider.dart';

class SystemHealthState {
  final bool isChecking;
  final ServerHealth health;
  final bool websocketConnected;
  final DateTime? lastChecked;

  SystemHealthState({
    this.isChecking = true,
    required this.health,
    this.websocketConnected = false,
    this.lastChecked,
  });

  String get overallStatus {
    if (isChecking && lastChecked == null) return 'checking';
    if (!health.backend) return 'offline';
    if (!health.ollama) return 'degraded';
    if (!websocketConnected) return 'degraded';
    return 'healthy';
  }

  SystemHealthState copyWith({
    bool? isChecking,
    ServerHealth? health,
    bool? websocketConnected,
    DateTime? lastChecked,
  }) {
    return SystemHealthState(
      isChecking: isChecking ?? this.isChecking,
      health: health ?? this.health,
      websocketConnected: websocketConnected ?? this.websocketConnected,
      lastChecked: lastChecked ?? this.lastChecked,
    );
  }
}

class HealthNotifier extends StateNotifier<SystemHealthState> {
  final ApiClient apiClient;
  final Ref ref;
  Timer? _timer;

  HealthNotifier(this.apiClient, this.ref) : super(
    SystemHealthState(
      isChecking: true,
      health: ServerHealth(backend: false, ollama: false, overallStatus: 'offline'),
      websocketConnected: false,
    )
  ) {
    _checkHealth();
    _timer = Timer.periodic(const Duration(seconds: 5), (_) => _checkHealth());
  }

  Future<void> _checkHealth() async {
    state = state.copyWith(isChecking: true);
    
    ServerHealth newHealth;
    try {
      newHealth = await apiClient.getHealth();
    } catch (e) {
      newHealth = ServerHealth(backend: false, ollama: false, overallStatus: 'offline');
    }

    // Determine WebSocket status based on LiveMetricsNotifier
    final liveMetrics = ref.read(liveMetricsProvider.notifier);
    final wsConnected = liveMetrics.secondsSinceLastUpdate < 5 && !ref.read(liveMetricsProvider).hasError;

    state = state.copyWith(
      isChecking: false,
      health: newHealth,
      websocketConnected: wsConnected,
      lastChecked: DateTime.now(),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

final healthProvider = StateNotifierProvider<HealthNotifier, SystemHealthState>((ref) {
  final client = ref.watch(apiClientProvider);
  return HealthNotifier(client, ref);
});
