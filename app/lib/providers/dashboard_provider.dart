import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:orynthex_monitor/data/api_client.dart';
import 'package:orynthex_monitor/providers/connection_provider.dart';

final apiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient(ref.watch(dioProvider));
});

final dashboardSummaryProvider = FutureProvider<DashboardSummary>((ref) async {
  final client = ref.watch(apiClientProvider);
  return client.getDashboardSummary();
});
