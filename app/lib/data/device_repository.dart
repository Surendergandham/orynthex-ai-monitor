import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:orynthex_monitor/providers/connection_provider.dart';
import 'package:orynthex_monitor/providers/dashboard_provider.dart';
import 'package:dio/dio.dart';

class DeviceInfo {
  final int id;
  final String deviceName;
  final String deviceType;
  final String operatingSystem;
  final String ipAddress;
  final DateTime? lastSeen;
  final bool isOnline;
  final int totalRequests;
  final int totalTokensGenerated;
  final String? favoriteModel;
  final List<String> sourceApps;

  DeviceInfo({
    required this.id,
    required this.deviceName,
    required this.deviceType,
    required this.operatingSystem,
    required this.ipAddress,
    this.lastSeen,
    required this.isOnline,
    required this.totalRequests,
    required this.totalTokensGenerated,
    this.favoriteModel,
    this.sourceApps = const [],
  });

  factory DeviceInfo.fromJson(Map<String, dynamic> json) {
    return DeviceInfo(
      id: json['id'],
      deviceName: json['device_name'],
      deviceType: json['device_type'],
      operatingSystem: json['operating_system'],
      ipAddress: json['ip_address'],
      lastSeen: json['last_seen'] != null ? DateTime.parse(json['last_seen']) : null,
      isOnline: json['is_online'] ?? false,
      totalRequests: json['total_requests'] ?? 0,
      totalTokensGenerated: json['total_tokens_generated'] ?? 0,
      favoriteModel: json['favorite_model'],
      sourceApps: List<String>.from(json['source_apps'] ?? []),
    );
  }
}

class DeviceDetails extends DeviceInfo {
  final DateTime? firstSeen;
  final List<Map<String, dynamic>> topModels;
  final List<Map<String, dynamic>> latestRequests;

  DeviceDetails({
    required super.id,
    required super.deviceName,
    required super.deviceType,
    required super.operatingSystem,
    required super.ipAddress,
    super.lastSeen,
    required super.isOnline,
    required super.totalRequests,
    required super.totalTokensGenerated,
    super.favoriteModel,
    super.sourceApps,
    this.firstSeen,
    this.topModels = const [],
    this.latestRequests = const [],
  });

  factory DeviceDetails.fromJson(Map<String, dynamic> json) {
    return DeviceDetails(
      id: json['id'],
      deviceName: json['device_name'],
      deviceType: json['device_type'],
      operatingSystem: json['operating_system'],
      ipAddress: json['ip_address'],
      firstSeen: json['first_seen'] != null ? DateTime.parse(json['first_seen']) : null,
      lastSeen: json['last_seen'] != null ? DateTime.parse(json['last_seen']) : null,
      isOnline: json['is_online'] ?? false,
      totalRequests: json['total_requests'] ?? 0,
      totalTokensGenerated: json['total_tokens_generated'] ?? 0,
      favoriteModel: json['favorite_model'],
      sourceApps: List<String>.from(json['source_apps'] ?? []),
      topModels: List<Map<String, dynamic>>.from(json['top_models'] ?? []),
      latestRequests: List<Map<String, dynamic>>.from(json['latest_requests'] ?? []),
    );
  }
}

class DeviceMetric {
  final DateTime timestamp;
  final int requests;
  final int tokens;

  DeviceMetric({required this.timestamp, required this.requests, required this.tokens});

  factory DeviceMetric.fromJson(Map<String, dynamic> json) {
    return DeviceMetric(
      timestamp: DateTime.parse(json['timestamp']),
      requests: json['requests'] ?? 0,
      tokens: json['tokens'] ?? 0,
    );
  }
}

class DeviceRepository {
  final Dio _dio;

  DeviceRepository(this._dio);

  Future<List<DeviceInfo>> getDevices() async {
    final response = await _dio.get('/devices/');
    return (response.data as List).map((e) => DeviceInfo.fromJson(e)).toList();
  }

  Future<DeviceDetails> getDeviceDetails(int id) async {
    final response = await _dio.get('/devices/$id');
    return DeviceDetails.fromJson(response.data);
  }

  Future<List<DeviceMetric>> getDeviceMetrics(int id) async {
    final response = await _dio.get('/devices/$id/metrics');
    return (response.data as List).map((e) => DeviceMetric.fromJson(e)).toList();
  }
}

final deviceRepositoryProvider = Provider((ref) {
  return DeviceRepository(ref.watch(dioProvider));
});

final devicesProvider = FutureProvider<List<DeviceInfo>>((ref) async {
  return ref.watch(deviceRepositoryProvider).getDevices();
});

final deviceDetailsProvider = FutureProvider.family<DeviceDetails, int>((ref, id) async {
  return ref.watch(deviceRepositoryProvider).getDeviceDetails(id);
});

final deviceMetricsProvider = FutureProvider.family<List<DeviceMetric>, int>((ref, id) async {
  return ref.watch(deviceRepositoryProvider).getDeviceMetrics(id);
});
