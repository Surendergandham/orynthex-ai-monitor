import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:orynthex_monitor/core/theme.dart';
import 'package:orynthex_monitor/data/log_repository.dart';
import 'package:orynthex_monitor/ui/logs/log_card.dart';
import 'package:orynthex_monitor/ui/widgets/glass_card.dart';

class LogsScreen extends ConsumerWidget {
  const LogsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(logsNotifierProvider);
    final notifier = ref.read(logsNotifierProvider.notifier);

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Logs', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.5, fontFamily: 'monospace')),
        backgroundColor: Colors.transparent,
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
                  if (state.stats != null) ...[
                    Row(
                      children: [
                        Expanded(child: _buildHeroStat('TOTAL', '${state.stats!.totalLogs}', AppTheme.blue)),
                        const SizedBox(width: 8),
                        Expanded(child: _buildHeroStat('WARNINGS', '${state.stats!.warnings}', AppTheme.orange)),
                        const SizedBox(width: 8),
                        Expanded(child: _buildHeroStat('ERRORS', '${state.stats!.errors}', AppTheme.red)),
                      ],
                    ),
                    const SizedBox(height: 16),
                  ],
                  // Search
                  Container(
                    height: 40,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.white.withOpacity(0.1)),
                    ),
                    child: TextField(
                      onSubmitted: notifier.setSearchQuery,
                      style: const TextStyle(color: Colors.white, fontFamily: 'monospace', fontSize: 13),
                      decoration: const InputDecoration(
                        hintText: 'grep...',
                        hintStyle: TextStyle(color: Colors.white38, fontFamily: 'monospace'),
                        icon: Icon(Icons.search, color: Colors.white38, size: 18),
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Filters
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: ['All', 'INFO', 'WARNING', 'ERROR', 'DEBUG', 'SUCCESS'].map((level) {
                        final isSelected = state.filterLevel == level;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8.0),
                          child: ChoiceChip(
                            label: Text(level, style: TextStyle(color: isSelected ? Colors.black : Colors.white, fontFamily: 'monospace', fontSize: 12)),
                            selected: isSelected,
                            onSelected: (val) {
                              if (val) notifier.setFilterLevel(level);
                            },
                            selectedColor: AppTheme.blue,
                            backgroundColor: Colors.white.withOpacity(0.05),
                            showCheckmark: false,
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('SYSTEM OUT', style: TextStyle(color: Colors.white38, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 2, fontFamily: 'monospace')),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppTheme.green.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: AppTheme.green.withOpacity(0.3)),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.play_arrow, color: AppTheme.green, size: 12),
                            SizedBox(width: 4),
                            Text('TAIL', style: TextStyle(color: AppTheme.green, fontSize: 10, fontWeight: FontWeight.bold, fontFamily: 'monospace')),
                          ],
                        ),
                      )
                    ],
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
          
          if (state.items.isEmpty && !state.isLoading)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(32.0),
                child: Center(child: Text('> No logs yet.', style: TextStyle(color: Colors.white54, fontFamily: 'monospace'))),
              ),
            )
          else
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  if (index >= state.items.length) {
                    notifier.loadMore();
                    return const Padding(
                      padding: EdgeInsets.all(32.0),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }
                  
                  return LogCard(log: state.items[index]);
                },
                childCount: state.items.length + (state.hasMore ? 1 : 0),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildHeroStat(String label, String value, Color color) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: Colors.white54, fontSize: 10, fontWeight: FontWeight.bold, fontFamily: 'monospace')),
          const SizedBox(height: 8),
          Text(value, style: TextStyle(color: color, fontSize: 24, fontWeight: FontWeight.bold, fontFamily: 'monospace')),
        ],
      ),
    );
  }
}
