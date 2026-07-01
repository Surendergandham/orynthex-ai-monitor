import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:orynthex_monitor/core/theme.dart';
import 'package:orynthex_monitor/data/requests_repository.dart';
import 'package:orynthex_monitor/ui/widgets/glass_card.dart';

final requestDetailsProvider = FutureProvider.family<RequestDetails, int>((ref, id) async {
  return ref.watch(requestsRepositoryProvider).getRequestDetails(id);
});

class RequestDetailsScreen extends ConsumerWidget {
  final int requestId;

  const RequestDetailsScreen({super.key, required this.requestId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detailsAsync = ref.watch(requestDetailsProvider(requestId));

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Request Details'),
        backgroundColor: Colors.transparent,
      ),
      body: detailsAsync.when(
        data: (req) {
          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      GlassCard(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(req.statusCode == 200 ? 'SUCCESS' : 'FAILED', style: TextStyle(color: req.statusCode == 200 ? AppTheme.green : AppTheme.red, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
                                Text(req.timestamp != null ? req.timestamp!.toLocal().toString() : '', style: const TextStyle(color: Colors.white54)),
                              ],
                            ),
                            const SizedBox(height: 24),
                            _buildMetaRow('Device', req.deviceName),
                            _buildMetaRow('IP Address', req.clientIp),
                            _buildMetaRow('Application', req.sourceApp),
                            _buildMetaRow('Model', req.modelName),
                            _buildMetaRow('Endpoint', req.endpoint),
                          ],
                        ),
                      ),
                      const SizedBox(height: 32),
                      const Text('PERFORMANCE', style: TextStyle(color: Colors.white54, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 2)),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: GlassCard(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('DURATION', style: TextStyle(color: Colors.white54, fontSize: 10, fontWeight: FontWeight.bold)),
                                  const SizedBox(height: 8),
                                  Text('${req.durationMs.toStringAsFixed(0)}ms', style: const TextStyle(color: AppTheme.blue, fontSize: 24, fontWeight: FontWeight.bold)),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: GlassCard(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('TOKENS/SEC', style: TextStyle(color: Colors.white54, fontSize: 10, fontWeight: FontWeight.bold)),
                                  const SizedBox(height: 8),
                                  Text(req.tokensPerSecond.toStringAsFixed(1), style: const TextStyle(color: AppTheme.purple, fontSize: 24, fontWeight: FontWeight.bold)),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      GlassCard(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          children: [
                            _buildMetaRow('Prompt Tokens', '${req.promptTokens}'),
                            _buildMetaRow('Completion Tokens', '${req.completionTokens}'),
                            _buildMetaRow('Total Tokens', '${req.totalTokens}'),
                            const SizedBox(height: 16),
                            const Divider(color: Colors.white10),
                            const SizedBox(height: 16),
                            _buildMetaRow('Est. OpenAI Cost', '\$${((req.promptTokens * 5 / 1000000) + (req.completionTokens * 15 / 1000000)).toStringAsFixed(5)}'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              )
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => Center(child: Text('Error: $e', style: const TextStyle(color: AppTheme.red))),
      ),
    );
  }

  Widget _buildMetaRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.white54, fontSize: 14)),
          Text(value, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
