import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:orynthex_monitor/providers/connection_provider.dart';

class SystemLogItem {
  final int id;
  final DateTime timestamp;
  final String level;
  final String source;
  final String message;
  final String? metadataJson;

  SystemLogItem.fromJson(Map<String, dynamic> json)
    : id = json['id'],
      timestamp = DateTime.parse(json['timestamp']),
      level = json['level'] ?? 'INFO',
      source = json['source'] ?? 'Unknown',
      message = json['message'] ?? '',
      metadataJson = json['metadata_json'];
}

class LogStats {
  final int totalLogs;
  final int warnings;
  final int errors;
  final DateTime? lastEvent;

  LogStats.fromJson(Map<String, dynamic> json)
    : totalLogs = json['total_logs'] ?? 0,
      warnings = json['warnings'] ?? 0,
      errors = json['errors'] ?? 0,
      lastEvent = json['last_event'] != null ? DateTime.parse(json['last_event']) : null;
}

class PaginatedLogs {
  final LogStats stats;
  final List<SystemLogItem> results;

  PaginatedLogs({required this.stats, required this.results});
}

class LogRepository {
  final Dio _dio;
  LogRepository(this._dio);

  Future<PaginatedLogs> getLogs({
    int limit = 100,
    int offset = 0,
    String? level,
    String? source,
    String? search,
  }) async {
    final params = {
      'limit': limit,
      'offset': offset,
      if (level != null && level != 'All') 'level': level,
      if (source != null && source != 'All') 'source': source,
      if (search != null && search.isNotEmpty) 'search': search,
    };
    
    final res = await _dio.get('/logs/', queryParameters: params);
    return PaginatedLogs(
      stats: LogStats.fromJson(res.data['stats']),
      results: (res.data['results'] as List).map((r) => SystemLogItem.fromJson(r)).toList(),
    );
  }
}

final logRepositoryProvider = Provider((ref) {
  return LogRepository(ref.watch(dioProvider));
});

class LogsState {
  final List<SystemLogItem> items;
  final LogStats? stats;
  final bool isLoading;
  final bool hasMore;
  final int page;
  final String? searchQuery;
  final String filterLevel;

  LogsState({
    this.items = const [],
    this.stats,
    this.isLoading = false,
    this.hasMore = true,
    this.page = 0,
    this.searchQuery,
    this.filterLevel = 'All',
  });

  LogsState copyWith({
    List<SystemLogItem>? items,
    LogStats? stats,
    bool? isLoading,
    bool? hasMore,
    int? page,
    String? searchQuery,
    String? filterLevel,
  }) {
    return LogsState(
      items: items ?? this.items,
      stats: stats ?? this.stats,
      isLoading: isLoading ?? this.isLoading,
      hasMore: hasMore ?? this.hasMore,
      page: page ?? this.page,
      searchQuery: searchQuery ?? this.searchQuery,
      filterLevel: filterLevel ?? this.filterLevel,
    );
  }
}

class LogsNotifier extends StateNotifier<LogsState> {
  final LogRepository repo;
  static const int pageSize = 100;

  LogsNotifier(this.repo) : super(LogsState()) {
    loadMore();
  }

  Future<void> loadMore() async {
    if (state.isLoading || !state.hasMore) return;
    state = state.copyWith(isLoading: true);

    try {
      final res = await repo.getLogs(
        limit: pageSize,
        offset: state.page * pageSize,
        level: state.filterLevel,
        search: state.searchQuery,
      );

      final newItems = [...state.items, ...res.results];
      
      state = state.copyWith(
        items: newItems,
        stats: res.stats,
        page: state.page + 1,
        hasMore: res.results.length == pageSize,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false);
    }
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query, items: [], page: 0, hasMore: true);
    loadMore();
  }

  void setFilterLevel(String level) {
    state = state.copyWith(filterLevel: level, items: [], page: 0, hasMore: true);
    loadMore();
  }
}

final logsNotifierProvider = StateNotifierProvider<LogsNotifier, LogsState>((ref) {
  return LogsNotifier(ref.watch(logRepositoryProvider));
});
