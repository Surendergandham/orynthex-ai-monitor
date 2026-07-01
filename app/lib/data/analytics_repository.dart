import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:orynthex_monitor/providers/connection_provider.dart';

enum TimeRange {
  lastHour,
  today,
  sevenDays,
  thirtyDays,
  ninetyDays,
  all
}

extension TimeRangeExtension on TimeRange {
  String get value {
    switch (this) {
      case TimeRange.lastHour: return 'lastHour';
      case TimeRange.today: return 'today';
      case TimeRange.sevenDays: return 'sevenDays';
      case TimeRange.thirtyDays: return 'thirtyDays';
      case TimeRange.ninetyDays: return 'ninetyDays';
      case TimeRange.all: return 'all';
    }
  }
  
  String get label {
    switch (this) {
      case TimeRange.lastHour: return 'Last Hour';
      case TimeRange.today: return 'Today';
      case TimeRange.sevenDays: return '7 Days';
      case TimeRange.thirtyDays: return '30 Days';
      case TimeRange.ninetyDays: return '90 Days';
      case TimeRange.all: return 'All Time';
    }
  }
}

class AnalyticsRepository {
  final Dio _dio;
  AnalyticsRepository(this._dio);

  Future<Map<String, dynamic>> getSummary(TimeRange range) async {
    final res = await _dio.get('/analytics/summary', queryParameters: {'time_range': range.value});
    return res.data;
  }
  
  Future<Map<String, dynamic>> getCosts(TimeRange range) async {
    final res = await _dio.get('/analytics/costs', queryParameters: {'time_range': range.value});
    return res.data;
  }

  Future<List<dynamic>> getTrends(TimeRange range) async {
    final res = await _dio.get('/analytics/trends', queryParameters: {'time_range': range.value});
    return res.data;
  }
  
  Future<List<dynamic>> getLeaderboard(String entity, TimeRange range) async {
    final res = await _dio.get('/analytics/$entity', queryParameters: {'time_range': range.value});
    return res.data;
  }

  Future<List<dynamic>> getAchievements() async {
    final res = await _dio.get('/analytics/achievements');
    return res.data;
  }
}

final analyticsRepositoryProvider = Provider((ref) {
  return AnalyticsRepository(ref.watch(dioProvider));
});
