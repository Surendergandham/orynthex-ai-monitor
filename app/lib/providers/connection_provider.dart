import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocalConnectionSettings {
  final String serverName;
  final String tailscaleIp;
  final String backendPort;
  final String ollamaPort;
  final bool useHttps;

  LocalConnectionSettings({
    this.serverName = '',
    this.tailscaleIp = '',
    this.backendPort = '8000',
    this.ollamaPort = '11434',
    this.useHttps = false,
  });

  bool get isConfigured => tailscaleIp.isNotEmpty;

  String get backendUrl => '${useHttps ? 'https' : 'http'}://$tailscaleIp:$backendPort';
  String get ollamaUrl => '${useHttps ? 'https' : 'http'}://$tailscaleIp:$ollamaPort';
  String get websocketUrl => '${useHttps ? 'wss' : 'ws'}://$tailscaleIp:$backendPort';

  LocalConnectionSettings copyWith({
    String? serverName,
    String? tailscaleIp,
    String? backendPort,
    String? ollamaPort,
    bool? useHttps,
  }) {
    return LocalConnectionSettings(
      serverName: serverName ?? this.serverName,
      tailscaleIp: tailscaleIp ?? this.tailscaleIp,
      backendPort: backendPort ?? this.backendPort,
      ollamaPort: ollamaPort ?? this.ollamaPort,
      useHttps: useHttps ?? this.useHttps,
    );
  }
}

class ConnectionNotifier extends StateNotifier<LocalConnectionSettings> {
  final SharedPreferences prefs;

  ConnectionNotifier(this.prefs) : super(LocalConnectionSettings()) {
    _load();
  }

  void _load() {
    final serverName = prefs.getString('server_name') ?? '';
    final ip = prefs.getString('tailscale_ip') ?? '';
    final bPort = prefs.getString('backend_port') ?? '8000';
    final oPort = prefs.getString('ollama_port') ?? '11434';
    final https = prefs.getBool('use_https') ?? false;

    state = LocalConnectionSettings(
      serverName: serverName,
      tailscaleIp: ip,
      backendPort: bPort,
      ollamaPort: oPort,
      useHttps: https,
    );
  }

  Future<void> updateSettings(LocalConnectionSettings s) async {
    await prefs.setString('server_name', s.serverName);
    await prefs.setString('tailscale_ip', s.tailscaleIp);
    await prefs.setString('backend_port', s.backendPort);
    await prefs.setString('ollama_port', s.ollamaPort);
    await prefs.setBool('use_https', s.useHttps);
    state = s;
  }
  
  Future<void> reset() async {
    await prefs.clear();
    state = LocalConnectionSettings();
  }
}

final sharedPrefsProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('Prefs not initialized'); // Handled in main.dart
});

final connectionProvider = StateNotifierProvider<ConnectionNotifier, LocalConnectionSettings>((ref) {
  return ConnectionNotifier(ref.watch(sharedPrefsProvider));
});

// Dynamic Dio Provider for Backend
final dioProvider = Provider<Dio>((ref) {
  final conn = ref.watch(connectionProvider);
  return Dio(BaseOptions(
    baseUrl: '${conn.backendUrl}/api',
    connectTimeout: const Duration(seconds: 5),
    receiveTimeout: const Duration(seconds: 10),
  ));
});

// Dynamic Dio Provider for Ollama (optional if we need direct Ollama calls)
final ollamaDioProvider = Provider<Dio>((ref) {
  final conn = ref.watch(connectionProvider);
  return Dio(BaseOptions(
    baseUrl: conn.ollamaUrl,
    connectTimeout: const Duration(seconds: 5),
  ));
});

// Provides a connection tester for Settings
class ConnectionTester {
  final Dio backendDio;
  final Dio ollamaDio;
  
  ConnectionTester(this.backendDio, this.ollamaDio);

  Future<bool> pingBackend() async {
    try {
      final res = await backendDio.get('/telemetry/status');
      return res.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  Future<bool> pingOllama() async {
    try {
      final res = await ollamaDio.get('/');
      return res.statusCode == 200;
    } catch (_) {
      return false;
    }
  }
}

final connectionTesterProvider = Provider((ref) {
  return ConnectionTester(ref.watch(dioProvider), ref.watch(ollamaDioProvider));
});
