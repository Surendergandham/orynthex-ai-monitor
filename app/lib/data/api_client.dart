import 'package:dio/dio.dart';

class MetricSnapshot {
  final double cpuPercent;
  final double ramPercent;
  final double ramUsedGb;
  final double ramTotalGb;
  final double gpuPercent;
  final double vramPercent;
  final double vramUsedGb;
  final double vramTotalGb;
  final double temperature;
  final double powerDrawWatts;
  final double networkRxKbps;
  final double networkTxKbps;
  final int totalBytesReceived;
  final int totalBytesSent;
  final DateTime timestamp;

  MetricSnapshot({
    required this.cpuPercent,
    required this.ramPercent,
    required this.ramUsedGb,
    required this.ramTotalGb,
    required this.gpuPercent,
    required this.vramPercent,
    required this.vramUsedGb,
    required this.vramTotalGb,
    required this.temperature,
    required this.powerDrawWatts,
    required this.networkRxKbps,
    required this.networkTxKbps,
    required this.totalBytesReceived,
    required this.totalBytesSent,
    required this.timestamp,
  });

  factory MetricSnapshot.fromJson(Map<String, dynamic> json) {
    return MetricSnapshot(
      cpuPercent: (json['cpu_percent'] ?? 0.0).toDouble(),
      ramPercent: (json['ram_percent'] ?? 0.0).toDouble(),
      ramUsedGb: (json['ram_used_gb'] ?? 0.0).toDouble(),
      ramTotalGb: (json['ram_total_gb'] ?? 0.0).toDouble(),
      gpuPercent: (json['gpu_percent'] ?? 0.0).toDouble(),
      vramPercent: (json['vram_percent'] ?? 0.0).toDouble(),
      vramUsedGb: (json['vram_used_gb'] ?? 0.0).toDouble(),
      vramTotalGb: (json['vram_total_gb'] ?? 0.0).toDouble(),
      temperature: (json['temperature'] ?? 0.0).toDouble(),
      powerDrawWatts: (json['power_draw_watts'] ?? 0.0).toDouble(),
      networkRxKbps: (json['network_rx_kbps'] ?? 0.0).toDouble(),
      networkTxKbps: (json['network_tx_kbps'] ?? 0.0).toDouble(),
      totalBytesReceived: json['total_bytes_received'] ?? 0,
      totalBytesSent: json['total_bytes_sent'] ?? 0,
      timestamp: json['timestamp'] != null ? DateTime.parse(json['timestamp']) : DateTime.now(),
    );
  }
}

class ActiveClient {
  final String clientId;
  final String deviceName;
  final String appName;
  final String platform;
  final DateTime lastSeen;
  final String currentModel;

  ActiveClient({
    required this.clientId,
    required this.deviceName,
    required this.appName,
    required this.platform,
    required this.lastSeen,
    required this.currentModel,
  });

  factory ActiveClient.fromJson(Map<String, dynamic> json) {
    return ActiveClient(
      clientId: json['client_id'] ?? '',
      deviceName: json['device_name'] ?? 'Unknown',
      appName: json['app_name'] ?? 'Unknown',
      platform: json['platform'] ?? 'Unknown',
      lastSeen: DateTime.parse(json['last_seen']),
      currentModel: json['current_model'] ?? 'Unknown',
    );
  }
}

class DashboardSummary {
  final String status;
  final MetricSnapshot? latestMetrics;
  final int activeClientsCount;
  final List<ActiveClient> activeClientsList;
  final int totalRequests;

  DashboardSummary({
    required this.status,
    this.latestMetrics,
    required this.activeClientsCount,
    required this.activeClientsList,
    required this.totalRequests,
  });

  factory DashboardSummary.fromJson(Map<String, dynamic> json) {
    return DashboardSummary(
      status: json['status'] ?? 'unknown',
      latestMetrics: json['latest_metrics'] != null
          ? MetricSnapshot.fromJson(json['latest_metrics'])
          : null,
      activeClientsCount: json['active_clients_count'] ?? 0,
      activeClientsList: (json['active_clients_list'] as List<dynamic>?)
              ?.map((e) => ActiveClient.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      totalRequests: json['total_requests'] ?? 0,
    );
  }
}

class ServerHealth {
  final bool backend;
  final bool ollama;
  final String overallStatus;

  ServerHealth({
    required this.backend,
    required this.ollama,
    required this.overallStatus,
  });

  factory ServerHealth.fromJson(Map<String, dynamic> json) {
    return ServerHealth(
      backend: json['backend'] ?? false,
      ollama: json['ollama'] ?? false,
      overallStatus: json['overall_status'] ?? 'offline',
    );
  }
}

class ApiClient {
  final Dio _dio;

  ApiClient(this._dio);

  Future<DashboardSummary> getDashboardSummary() async {
    try {
      final response = await _dio.get('/dashboard/');
      return DashboardSummary.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to fetch dashboard summary: $e');
    }
  }

  Future<ServerHealth> getHealth() async {
    try {
      final response = await _dio.get('/health/');
      return ServerHealth.fromJson(response.data);
    } catch (e) {
      // If we fail to reach the backend, we are completely offline
      return ServerHealth(
        backend: false,
        ollama: false,
        overallStatus: 'offline',
      );
    }
  }

  Future<List<OllamaModel>> getModels() async {
    try {
      final response = await _dio.get('/models/');
      if (response.data['models'] != null) {
        final List<OllamaModel> parsedModels = [];
        for (var e in response.data['models']) {
          try {
            parsedModels.add(OllamaModel.fromJson(e));
          } catch (parseErr) {
            // Skip invalid models instead of crashing the whole list
          }
        }
        return parsedModels;
      }
      return [];
    } catch (e) {
      throw Exception('Failed to fetch models: $e');
    }
  }

  Future<List<OllamaProcess>> getRunningModels() async {
    try {
      final response = await _dio.get('/models/ps');
      if (response.data['models'] != null) {
        final List<OllamaProcess> parsedProcs = [];
        for (var e in response.data['models']) {
          try {
            parsedProcs.add(OllamaProcess.fromJson(e));
          } catch (parseErr) {}
        }
        return parsedProcs;
      }
      return [];
    } catch (e) {
      throw Exception('Failed to fetch running models: $e');
    }
  }
}

class OllamaModel {
  final String name;
  final String modifiedAt;
  final int size;
  final String digest;
  final OllamaModelDetails details;

  OllamaModel({
    required this.name,
    required this.modifiedAt,
    required this.size,
    required this.digest,
    required this.details,
  });

  factory OllamaModel.fromJson(Map<String, dynamic> json) {
    return OllamaModel(
      name: json['name'] ?? '',
      modifiedAt: json['modified_at'] ?? '',
      size: (json['size'] as num?)?.toInt() ?? 0,
      digest: json['digest'] ?? '',
      details: OllamaModelDetails.fromJson(json['details'] ?? {}),
    );
  }
}

class OllamaModelDetails {
  final String format;
  final String family;
  final String parameterSize;
  final String quantizationLevel;

  OllamaModelDetails({
    required this.format,
    required this.family,
    required this.parameterSize,
    required this.quantizationLevel,
  });

  factory OllamaModelDetails.fromJson(Map<String, dynamic> json) {
    return OllamaModelDetails(
      format: json['format'] ?? '',
      family: json['family'] ?? '',
      parameterSize: json['parameter_size'] ?? '',
      quantizationLevel: json['quantization_level'] ?? '',
    );
  }
}

class OllamaProcess {
  final String name;
  final String model;
  final int size;
  final int sizeVram;
  final String digest;
  final OllamaModelDetails? details;

  OllamaProcess({
    required this.name,
    required this.model,
    required this.size,
    required this.sizeVram,
    required this.digest,
    this.details,
  });

  factory OllamaProcess.fromJson(Map<String, dynamic> json) {
    return OllamaProcess(
      name: json['name'] ?? '',
      model: json['model'] ?? '',
      size: (json['size'] as num?)?.toInt() ?? 0,
      sizeVram: (json['size_vram'] as num?)?.toInt() ?? 0,
      digest: json['digest'] ?? '',
      details: json['details'] != null ? OllamaModelDetails.fromJson(json['details']) : null,
    );
  }
}
