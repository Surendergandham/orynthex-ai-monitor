import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:orynthex_monitor/core/theme.dart';
import 'package:orynthex_monitor/data/analytics_repository.dart';
import 'package:orynthex_monitor/data/requests_repository.dart';
import 'package:orynthex_monitor/ui/widgets/glass_card.dart';

final selectedTimeRangeProvider = StateProvider<TimeRange>((ref) => TimeRange.sevenDays);

final analyticsSummaryProvider = FutureProvider((ref) async {
  final range = ref.watch(selectedTimeRangeProvider);
  return ref.watch(analyticsRepositoryProvider).getSummary(range);
});

final analyticsCostsProvider = FutureProvider((ref) async {
  final range = ref.watch(selectedTimeRangeProvider);
  return ref.watch(analyticsRepositoryProvider).getCosts(range);
});

class RequestsScreen extends ConsumerWidget {
  const RequestsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final range = ref.watch(selectedTimeRangeProvider);
    final summaryAsync = ref.watch(analyticsSummaryProvider);
    final costsAsync = ref.watch(analyticsCostsProvider);
    final requestsState = ref.watch(requestsNotifierProvider);
    final requestsNotifier = ref.read(requestsNotifierProvider.notifier);

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Analytics', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.5)),
        backgroundColor: Colors.transparent,
        actions: [
          DropdownButton<TimeRange>(
            dropdownColor: AppTheme.cardColor,
            value: range,
            icon: const Icon(Icons.arrow_drop_down, color: Colors.white54),
            underline: const SizedBox(),
            style: const TextStyle(color: Colors.white, fontSize: 12),
            items: TimeRange.values.map((tr) {
              return DropdownMenuItem(value: tr, child: Text(tr.label));
            }).toList(),
            onChanged: (v) {
              if (v != null) ref.read(selectedTimeRangeProvider.notifier).state = v;
            },
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Hero Section
                  Row(
                    children: [
                      Expanded(
                        child: GlassCard(
                          padding: const EdgeInsets.all(16),
                          child: summaryAsync.when(
                            data: (data) => Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('TOTAL REQUESTS', style: TextStyle(color: Colors.white54, fontSize: 10, fontWeight: FontWeight.bold)),
                                const SizedBox(height: 8),
                                Text('${data['total_requests']}', style: const TextStyle(color: AppTheme.blue, fontSize: 24, fontWeight: FontWeight.bold)),
                              ],
                            ),
                            loading: () => const Center(child: CircularProgressIndicator()),
                            error: (e, s) => const Text('Error', style: TextStyle(color: AppTheme.red)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: GlassCard(
                          padding: const EdgeInsets.all(16),
                          child: summaryAsync.when(
                            data: (data) => Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('TOTAL TOKENS', style: TextStyle(color: Colors.white54, fontSize: 10, fontWeight: FontWeight.bold)),
                                const SizedBox(height: 8),
                                Text('${(data['total_tokens'] / 1000).toStringAsFixed(1)}k', style: const TextStyle(color: AppTheme.purple, fontSize: 24, fontWeight: FontWeight.bold)),
                              ],
                            ),
                            loading: () => const Center(child: CircularProgressIndicator()),
                            error: (e, s) => const Text('Error'),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: GlassCard(
                          padding: const EdgeInsets.all(16),
                          child: summaryAsync.when(
                            data: (data) => Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('AVG LATENCY', style: TextStyle(color: Colors.white54, fontSize: 10, fontWeight: FontWeight.bold)),
                                const SizedBox(height: 8),
                                Text('${(data['avg_duration_ms'] ?? 0).toStringAsFixed(0)}ms', style: const TextStyle(color: AppTheme.orange, fontSize: 24, fontWeight: FontWeight.bold)),
                              ],
                            ),
                            loading: () => const Center(child: CircularProgressIndicator()),
                            error: (e, s) => const Text('Error'),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: GlassCard(
                          padding: const EdgeInsets.all(16),
                          child: costsAsync.when(
                            data: (data) => Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('NET SAVINGS', style: TextStyle(color: Colors.white54, fontSize: 10, fontWeight: FontWeight.bold)),
                                const SizedBox(height: 8),
                                Text('\$${(data['net_savings']).toStringAsFixed(2)}', style: const TextStyle(color: AppTheme.green, fontSize: 24, fontWeight: FontWeight.bold)),
                              ],
                            ),
                            loading: () => const Center(child: CircularProgressIndicator()),
                            error: (e, s) => const Text('Error'),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  
                  // Search Bar
                  Container(
                    height: 48,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: TextField(
                      onSubmitted: requestsNotifier.setSearchQuery,
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(
                        hintText: 'Search model, device, app...',
                        hintStyle: TextStyle(color: Colors.white38),
                        icon: Icon(Icons.search, color: Colors.white38),
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  const Text('REQUEST LOG', style: TextStyle(color: Colors.white54, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 2)),
                ],
              ),
            ),
          ),
          
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                if (index >= requestsState.items.length) {
                  requestsNotifier.loadMore();
                  return const Padding(
                    padding: EdgeInsets.all(32.0),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                
                final req = requestsState.items[index];
                return InkWell(
                  onTap: () => context.push('/requests/${req.id}'),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      border: Border(bottom: BorderSide(color: Colors.white.withOpacity(0.05))),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 8, height: 8,
                          decoration: BoxDecoration(
                            color: req.statusCode == 200 ? AppTheme.green : AppTheme.red,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('${req.sourceApp} → ${req.modelName}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 4),
                              Text('${req.deviceName} • ${req.totalTokens} tokens • ${req.durationMs.toStringAsFixed(0)}ms', style: const TextStyle(color: Colors.white54, fontSize: 12)),
                            ],
                          ),
                        ),
                        Text(
                          req.timestamp != null ? req.timestamp!.toLocal().toString().substring(11, 16) : '',
                          style: const TextStyle(color: Colors.white38, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                );
              },
              childCount: requestsState.items.length + (requestsState.hasMore ? 1 : 0),
            ),
          ),
        ],
      ),
    );
  }
}
