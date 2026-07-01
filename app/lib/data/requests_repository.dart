import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:orynthex_monitor/providers/connection_provider.dart';

class RequestLogItem {
  final int id;
  final DateTime? timestamp;
  final String deviceName;
  final String sourceApp;
  final String modelName;
  final double durationMs;
  final int totalTokens;
  final int statusCode;

  RequestLogItem.fromJson(Map<String, dynamic> json)
    : id = json['id'],
      timestamp = json['timestamp'] != null ? DateTime.parse(json['timestamp']) : null,
      deviceName = json['device_name'] ?? 'Unknown',
      sourceApp = json['source_app'] ?? 'Unknown',
      modelName = json['model_name'] ?? 'Unknown',
      durationMs = json['duration_ms'] ?? 0.0,
      totalTokens = json['total_tokens'] ?? 0,
      statusCode = json['status_code'] ?? 200;
}

class RequestDetails extends RequestLogItem {
  final int promptTokens;
  final int completionTokens;
  final double tokensPerSecond;
  final String clientIp;
  final String endpoint;

  RequestDetails.fromJson(Map<String, dynamic> json)
    : promptTokens = json['prompt_tokens'] ?? 0,
      completionTokens = json['completion_tokens'] ?? 0,
      tokensPerSecond = json['tokens_per_second'] ?? 0.0,
      clientIp = json['client_ip'] ?? 'Unknown',
      endpoint = json['endpoint'] ?? 'Unknown',
      super.fromJson(json);
}

class PaginatedRequests {
  final int totalCount;
  final List<RequestLogItem> results;

  PaginatedRequests({required this.totalCount, required this.results});
}

class RequestsRepository {
  final Dio _dio;
  RequestsRepository(this._dio);

  Future<PaginatedRequests> getRequests({
    int limit = 50,
    int offset = 0,
    int? deviceId,
    String? app,
    String? model,
    int? statusCode,
    String? search,
    String sortBy = 'timestamp',
    String sortDirection = 'desc',
  }) async {
    final params = {
      'limit': limit,
      'offset': offset,
      if (deviceId != null) 'device_id': deviceId,
      if (app != null) 'app': app,
      if (model != null) 'model': model,
      if (statusCode != null) 'status_code': statusCode,
      if (search != null && search.isNotEmpty) 'search': search,
      'sort_by': sortBy,
      'sort_direction': sortDirection,
    };
    
    final res = await _dio.get('/requests/', queryParameters: params);
    return PaginatedRequests(
      totalCount: res.data['total_count'],
      results: (res.data['results'] as List).map((r) => RequestLogItem.fromJson(r)).toList(),
    );
  }

  Future<RequestDetails> getRequestDetails(int id) async {
    final res = await _dio.get('/requests/$id');
    return RequestDetails.fromJson(res.data);
  }
}

final requestsRepositoryProvider = Provider((ref) {
  return RequestsRepository(ref.watch(dioProvider));
});

class RequestsState {
  final List<RequestLogItem> items;
  final int totalCount;
  final bool isLoading;
  final bool hasMore;
  final int page;
  final String? searchQuery;
  final String sortBy;
  final String sortDirection;

  RequestsState({
    this.items = const [],
    this.totalCount = 0,
    this.isLoading = false,
    this.hasMore = true,
    this.page = 0,
    this.searchQuery,
    this.sortBy = 'timestamp',
    this.sortDirection = 'desc',
  });

  RequestsState copyWith({
    List<RequestLogItem>? items,
    int? totalCount,
    bool? isLoading,
    bool? hasMore,
    int? page,
    String? searchQuery,
    String? sortBy,
    String? sortDirection,
  }) {
    return RequestsState(
      items: items ?? this.items,
      totalCount: totalCount ?? this.totalCount,
      isLoading: isLoading ?? this.isLoading,
      hasMore: hasMore ?? this.hasMore,
      page: page ?? this.page,
      searchQuery: searchQuery ?? this.searchQuery,
      sortBy: sortBy ?? this.sortBy,
      sortDirection: sortDirection ?? this.sortDirection,
    );
  }
}

class RequestsNotifier extends StateNotifier<RequestsState> {
  final RequestsRepository repo;
  static const int pageSize = 50;

  RequestsNotifier(this.repo) : super(RequestsState()) {
    loadMore();
  }

  Future<void> loadMore() async {
    if (state.isLoading || !state.hasMore) return;

    state = state.copyWith(isLoading: true);

    try {
      final res = await repo.getRequests(
        limit: pageSize,
        offset: state.page * pageSize,
        search: state.searchQuery,
        sortBy: state.sortBy,
        sortDirection: state.sortDirection,
      );

      final newItems = [...state.items, ...res.results];
      
      state = state.copyWith(
        items: newItems,
        totalCount: res.totalCount,
        page: state.page + 1,
        hasMore: newItems.length < res.totalCount,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false);
    }
  }

  void setSearchQuery(String query) {
    state = state.copyWith(
      searchQuery: query,
      items: [],
      page: 0,
      hasMore: true,
    );
    loadMore();
  }

  void setSort(String sortBy, String sortDirection) {
    state = state.copyWith(
      sortBy: sortBy,
      sortDirection: sortDirection,
      items: [],
      page: 0,
      hasMore: true,
    );
    loadMore();
  }
}

final requestsNotifierProvider = StateNotifierProvider<RequestsNotifier, RequestsState>((ref) {
  final repo = ref.watch(requestsRepositoryProvider);
  return RequestsNotifier(repo);
});
