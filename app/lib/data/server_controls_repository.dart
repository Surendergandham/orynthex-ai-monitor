import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:orynthex_monitor/providers/connection_provider.dart';

class ServerStatus {
  final String status;
  final String uptime;
  final double cpuPercent;
  final double ramPercent;
  final int activeRequests;

  ServerStatus({
    required this.status,
    required this.uptime,
    required this.cpuPercent,
    required this.ramPercent,
    required this.activeRequests,
  });

  factory ServerStatus.fromJson(Map<String, dynamic> json) {
    return ServerStatus(
      status: json['status'] ?? 'unknown',
      uptime: json['uptime'] ?? '0m',
      cpuPercent: json['cpu_percent'] ?? 0.0,
      ramPercent: json['ram_percent'] ?? 0.0,
      activeRequests: json['active_requests'] ?? 0,
    );
  }
}

class ServerControlsRepository {
  final Dio _dio;
  ServerControlsRepository(this._dio);

  Future<ServerStatus> getStatus() async {
    final res = await _dio.get('/server/status');
    return ServerStatus.fromJson(res.data);
  }

  Future<String> restartServer() async {
    final res = await _dio.post('/server/restart');
    return res.data['message'] ?? 'Command sent';
  }

  Future<String> shutdownServer() async {
    final res = await _dio.post('/server/shutdown');
    return res.data['message'] ?? 'Command sent';
  }

  Future<String> restartBackend() async {
    final res = await _dio.post('/server/restart_backend');
    return res.data['message'] ?? 'Command sent';
  }

  Future<String> restartOllama() async {
    final res = await _dio.post('/ollama/restart');
    return res.data['message'] ?? 'Command sent';
  }

  Future<String> pullModel(String modelName) async {
    final res = await _dio.post('/models/pull', data: {'model_name': modelName});
    return res.data['message'] ?? 'Command sent';
  }

  Future<String> preloadModel(String modelName) async {
    final res = await _dio.post('/models/preload', data: {'model_name': modelName});
    return res.data['message'] ?? 'Command sent';
  }

  Future<String> unloadModel(String modelName) async {
    final res = await _dio.post('/models/unload', data: {'model_name': modelName});
    return res.data['message'] ?? 'Command sent';
  }
}

final serverControlsRepositoryProvider = Provider((ref) {
  return ServerControlsRepository(ref.watch(dioProvider));
});
