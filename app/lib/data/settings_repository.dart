import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:orynthex_monitor/providers/connection_provider.dart';

class AppSettings {
  final String serverName;
  final int refreshIntervalMs;
  final String defaultTimeRange;
  final bool enableMockMode;
  
  final String tailscaleIp;
  final String ollamaUrl;
  final String backendUrl;
  
  final double cpuThreshold;
  final double ramThreshold;
  final double gpuThreshold;
  final double diskThreshold;
  final double tempThreshold;
  
  final bool notifyModelPull;
  final bool notifyServerOffline;
  final bool notifyOllamaRestart;
  final bool notifyNewDevice;
  
  final String currency;
  final double costPerKwh;
  final double defaultPowerDraw;
  final double gpt4oInput;
  final double gpt4oOutput;
  final double claudeInput;
  final double claudeOutput;
  
  final String themeMode;
  final String accentColor;
  final double glassIntensity;
  final bool reduceAnimations;
  
  final bool devEnableMockData;
  final bool devEnableServerActions;
  final bool devEnableDebugLogs;

  AppSettings({
    this.serverName = 'Living Room AI',
    this.refreshIntervalMs = 2000,
    this.defaultTimeRange = 'sevenDays',
    this.enableMockMode = false,
    
    this.tailscaleIp = '100.100.100.100',
    this.ollamaUrl = 'http://127.0.0.1:11434',
    this.backendUrl = 'http://127.0.0.1:8000',
    
    this.cpuThreshold = 85.0,
    this.ramThreshold = 90.0,
    this.gpuThreshold = 95.0,
    this.diskThreshold = 90.0,
    this.tempThreshold = 80.0,
    
    this.notifyModelPull = true,
    this.notifyServerOffline = true,
    this.notifyOllamaRestart = false,
    this.notifyNewDevice = true,
    
    this.currency = 'USD',
    this.costPerKwh = 0.10,
    this.defaultPowerDraw = 400.0,
    this.gpt4oInput = 5.0,
    this.gpt4oOutput = 15.0,
    this.claudeInput = 3.0,
    this.claudeOutput = 15.0,
    
    this.themeMode = 'dark',
    this.accentColor = 'blue',
    this.glassIntensity = 0.55,
    this.reduceAnimations = false,
    
    this.devEnableMockData = false,
    this.devEnableServerActions = false,
    this.devEnableDebugLogs = false,
  });

  AppSettings copyWith({
    String? serverName,
    int? refreshIntervalMs,
    String? defaultTimeRange,
    bool? enableMockMode,
    String? tailscaleIp,
    String? ollamaUrl,
    String? backendUrl,
    double? cpuThreshold,
    double? ramThreshold,
    double? gpuThreshold,
    double? diskThreshold,
    double? tempThreshold,
    bool? notifyModelPull,
    bool? notifyServerOffline,
    bool? notifyOllamaRestart,
    bool? notifyNewDevice,
    String? currency,
    double? costPerKwh,
    double? defaultPowerDraw,
    double? gpt4oInput,
    double? gpt4oOutput,
    double? claudeInput,
    double? claudeOutput,
    String? themeMode,
    String? accentColor,
    double? glassIntensity,
    bool? reduceAnimations,
    bool? devEnableMockData,
    bool? devEnableServerActions,
    bool? devEnableDebugLogs,
  }) {
    return AppSettings(
      serverName: serverName ?? this.serverName,
      refreshIntervalMs: refreshIntervalMs ?? this.refreshIntervalMs,
      defaultTimeRange: defaultTimeRange ?? this.defaultTimeRange,
      enableMockMode: enableMockMode ?? this.enableMockMode,
      tailscaleIp: tailscaleIp ?? this.tailscaleIp,
      ollamaUrl: ollamaUrl ?? this.ollamaUrl,
      backendUrl: backendUrl ?? this.backendUrl,
      cpuThreshold: cpuThreshold ?? this.cpuThreshold,
      ramThreshold: ramThreshold ?? this.ramThreshold,
      gpuThreshold: gpuThreshold ?? this.gpuThreshold,
      diskThreshold: diskThreshold ?? this.diskThreshold,
      tempThreshold: tempThreshold ?? this.tempThreshold,
      notifyModelPull: notifyModelPull ?? this.notifyModelPull,
      notifyServerOffline: notifyServerOffline ?? this.notifyServerOffline,
      notifyOllamaRestart: notifyOllamaRestart ?? this.notifyOllamaRestart,
      notifyNewDevice: notifyNewDevice ?? this.notifyNewDevice,
      currency: currency ?? this.currency,
      costPerKwh: costPerKwh ?? this.costPerKwh,
      defaultPowerDraw: defaultPowerDraw ?? this.defaultPowerDraw,
      gpt4oInput: gpt4oInput ?? this.gpt4oInput,
      gpt4oOutput: gpt4oOutput ?? this.gpt4oOutput,
      claudeInput: claudeInput ?? this.claudeInput,
      claudeOutput: claudeOutput ?? this.claudeOutput,
      themeMode: themeMode ?? this.themeMode,
      accentColor: accentColor ?? this.accentColor,
      glassIntensity: glassIntensity ?? this.glassIntensity,
      reduceAnimations: reduceAnimations ?? this.reduceAnimations,
      devEnableMockData: devEnableMockData ?? this.devEnableMockData,
      devEnableServerActions: devEnableServerActions ?? this.devEnableServerActions,
      devEnableDebugLogs: devEnableDebugLogs ?? this.devEnableDebugLogs,
    );
  }

  factory AppSettings.fromMap(Map<String, dynamic> map) {
    return AppSettings(
      serverName: map['server_name'] ?? 'Living Room AI',
      refreshIntervalMs: int.tryParse(map['refresh_interval_ms']?.toString() ?? '2000') ?? 2000,
      defaultTimeRange: map['default_time_range'] ?? 'sevenDays',
      enableMockMode: map['enable_mock_mode'] == 'true',
      
      tailscaleIp: map['tailscale_ip'] ?? '100.100.100.100',
      ollamaUrl: map['ollama_url'] ?? 'http://127.0.0.1:11434',
      backendUrl: map['backend_url'] ?? 'http://127.0.0.1:8000',
      
      cpuThreshold: double.tryParse(map['cpu_threshold']?.toString() ?? '85.0') ?? 85.0,
      ramThreshold: double.tryParse(map['ram_threshold']?.toString() ?? '90.0') ?? 90.0,
      gpuThreshold: double.tryParse(map['gpu_threshold']?.toString() ?? '95.0') ?? 95.0,
      diskThreshold: double.tryParse(map['disk_threshold']?.toString() ?? '90.0') ?? 90.0,
      tempThreshold: double.tryParse(map['temp_threshold']?.toString() ?? '80.0') ?? 80.0,
      
      notifyModelPull: map['notify_model_pull'] != 'false',
      notifyServerOffline: map['notify_server_offline'] != 'false',
      notifyOllamaRestart: map['notify_ollama_restart'] == 'true',
      notifyNewDevice: map['notify_new_device'] != 'false',
      
      currency: map['currency'] ?? 'USD',
      costPerKwh: double.tryParse(map['cost_per_kwh']?.toString() ?? '0.10') ?? 0.10,
      defaultPowerDraw: double.tryParse(map['power_draw_watts']?.toString() ?? '400.0') ?? 400.0,
      gpt4oInput: double.tryParse(map['gpt4o_input_per_million']?.toString() ?? '5.0') ?? 5.0,
      gpt4oOutput: double.tryParse(map['gpt4o_output_per_million']?.toString() ?? '15.0') ?? 15.0,
      claudeInput: double.tryParse(map['claude_input_per_million']?.toString() ?? '3.0') ?? 3.0,
      claudeOutput: double.tryParse(map['claude_output_per_million']?.toString() ?? '15.0') ?? 15.0,
      
      themeMode: map['theme_mode'] ?? 'dark',
      accentColor: map['accent_color'] ?? 'blue',
      glassIntensity: double.tryParse(map['glass_intensity']?.toString() ?? '0.55') ?? 0.55,
      reduceAnimations: map['reduce_animations'] == 'true',
      
      devEnableMockData: map['dev_enable_mock_data'] == 'true',
      devEnableServerActions: map['dev_enable_server_actions'] == 'true',
      devEnableDebugLogs: map['dev_enable_debug_logs'] == 'true',
    );
  }

  Map<String, String> toMap() {
    return {
      'server_name': serverName,
      'refresh_interval_ms': refreshIntervalMs.toString(),
      'default_time_range': defaultTimeRange,
      'enable_mock_mode': enableMockMode.toString(),
      
      'tailscale_ip': tailscaleIp,
      'ollama_url': ollamaUrl,
      'backend_url': backendUrl,
      
      'cpu_threshold': cpuThreshold.toString(),
      'ram_threshold': ramThreshold.toString(),
      'gpu_threshold': gpuThreshold.toString(),
      'disk_threshold': diskThreshold.toString(),
      'temp_threshold': tempThreshold.toString(),
      
      'notify_model_pull': notifyModelPull.toString(),
      'notify_server_offline': notifyServerOffline.toString(),
      'notify_ollama_restart': notifyOllamaRestart.toString(),
      'notify_new_device': notifyNewDevice.toString(),
      
      'currency': currency,
      'cost_per_kwh': costPerKwh.toString(),
      'power_draw_watts': defaultPowerDraw.toString(),
      'gpt4o_input_per_million': gpt4oInput.toString(),
      'gpt4o_output_per_million': gpt4oOutput.toString(),
      'claude_input_per_million': claudeInput.toString(),
      'claude_output_per_million': claudeOutput.toString(),
      
      'theme_mode': themeMode,
      'accent_color': accentColor,
      'glass_intensity': glassIntensity.toString(),
      'reduce_animations': reduceAnimations.toString(),
      
      'dev_enable_mock_data': devEnableMockData.toString(),
      'dev_enable_server_actions': devEnableServerActions.toString(),
      'dev_enable_debug_logs': devEnableDebugLogs.toString(),
    };
  }
}

class SettingsRepository {
  final Dio _dio;
  SettingsRepository(this._dio);

  Future<AppSettings> getSettings() async {
    try {
      final res = await _dio.get('/settings/');
      return AppSettings.fromMap(res.data);
    } catch (e) {
      return AppSettings(); // Return defaults on error
    }
  }

  Future<void> updateSettings(AppSettings settings) async {
    await _dio.post('/settings/', data: {
      'settings': settings.toMap(),
    });
  }
}

final settingsRepositoryProvider = Provider((ref) {
  return SettingsRepository(ref.watch(dioProvider));
});

class SettingsNotifier extends StateNotifier<AsyncValue<AppSettings>> {
  final SettingsRepository repo;

  SettingsNotifier(this.repo) : super(const AsyncValue.loading()) {
    loadSettings();
  }

  Future<void> loadSettings() async {
    state = const AsyncValue.loading();
    try {
      final settings = await repo.getSettings();
      state = AsyncValue.data(settings);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> updateSetting(AppSettings newSettings) async {
    state = AsyncValue.data(newSettings);
    try {
      await repo.updateSettings(newSettings);
    } catch (e) {
      // Revert or show error
      loadSettings();
    }
  }
}

final settingsNotifierProvider = StateNotifierProvider<SettingsNotifier, AsyncValue<AppSettings>>((ref) {
  return SettingsNotifier(ref.watch(settingsRepositoryProvider));
});
