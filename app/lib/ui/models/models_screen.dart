import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:orynthex_monitor/core/theme.dart';
import 'package:orynthex_monitor/data/model_repository.dart';
import 'package:orynthex_monitor/ui/models/model_card.dart';
import 'package:orynthex_monitor/ui/widgets/glass_card.dart';

class ModelsScreen extends ConsumerWidget {
  const ModelsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final modelsAsync = ref.watch(modelsNotifierProvider);
    final notifier = ref.read(modelsNotifierProvider.notifier);

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Models', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.5)),
        backgroundColor: Colors.transparent,
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline),
            tooltip: 'Pull new model',
            onPressed: () {
              // Trigger pull dialog
            },
          )
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await notifier.refresh();
        },
        child: modelsAsync.when(
          data: (state) {
            final models = state.displayedModels;
            final loadedModels = state.allModels.where((m) => m.isLoaded).toList();
            final diskUsage = state.allModels.fold(0.0, (sum, m) => sum + m.sizeGb);
            final vramUsage = loadedModels.fold(0.0, (sum, m) => sum + m.vramGb);

            return CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Hero Section
                        GlassCard(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('INFRASTRUCTURE', style: TextStyle(color: Colors.white54, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
                              const SizedBox(height: 20),
                              Row(
                                children: [
                                  Expanded(child: _buildHeroStat('INSTALLED', '${models.length}', AppTheme.blue)),
                                  Expanded(child: _buildHeroStat('LOADED', '${loadedModels.length}', AppTheme.green)),
                                ],
                              ),
                              const SizedBox(height: 20),
                              Row(
                                children: [
                                  Expanded(child: _buildHeroStat('DISK', '${diskUsage.toStringAsFixed(1)} GB', AppTheme.cyan)),
                                  Expanded(child: _buildHeroStat('VRAM', '${vramUsage.toStringAsFixed(1)} GB', AppTheme.purple)),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 32),
                        // Search and Filter Row
                        Row(
                          children: [
                            Expanded(
                              child: Container(
                                height: 40,
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.05),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: TextField(
                                  onChanged: notifier.setSearchQuery,
                                  style: const TextStyle(color: Colors.white, fontSize: 14),
                                  decoration: const InputDecoration(
                                    hintText: 'Search models...',
                                    hintStyle: TextStyle(color: Colors.white38),
                                    prefixIcon: Icon(Icons.search, color: Colors.white38, size: 20),
                                    border: InputBorder.none,
                                    contentPadding: EdgeInsets.symmetric(vertical: 10),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            DropdownButton<String>(
                              dropdownColor: AppTheme.cardColor,
                              value: state.sortBy,
                              icon: const Icon(Icons.sort, color: Colors.white54, size: 20),
                              underline: const SizedBox(),
                              style: const TextStyle(color: Colors.white, fontSize: 12),
                              items: ['Name', 'Size', 'VRAM Usage'].map((s) {
                                return DropdownMenuItem(value: s, child: Text(s));
                              }).toList(),
                              onChanged: (v) { if (v != null) notifier.setSort(v); },
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        const Text('AVAILABLE MODELS', style: TextStyle(color: Colors.white54, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 2)),
                      ],
                    ),
                  ),
                ),
                if (models.isEmpty)
                  const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.all(32.0),
                      child: Center(
                        child: Text('No models found.', style: TextStyle(color: Colors.white54)),
                      ),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.only(left: 16, right: 16, bottom: 100),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final model = models[index];
                          final isFavorite = state.favorites.contains(model.model.name);
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 16.0),
                            child: GestureDetector(
                              onTap: () => _showModelDetails(context, model),
                              child: ModelCard(
                                model: model,
                                isFavorite: isFavorite,
                                onFavoriteToggle: () => notifier.toggleFavorite(model.model.name),
                              ),
                            ),
                          );
                        },
                        childCount: models.length,
                      ),
                    ),
                  )
              ],
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, stack) => Center(
            child: Padding(
              padding: const EdgeInsets.all(32.0),
              child: Text(
                'Failed to fetch models: $err\nEnsure your backend server can reach Ollama.', 
                textAlign: TextAlign.center, 
                style: const TextStyle(color: AppTheme.red)
              ),
            )
          ),
        ),
      ),
    );
  }

  Widget _buildHeroStat(String label, String value, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.white54, fontSize: 10, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text(value, style: TextStyle(color: color, fontSize: 24, fontWeight: FontWeight.bold)),
      ],
    );
  }

  void _showModelDetails(BuildContext context, EnrichedModel model) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) {
        return Container(
          decoration: BoxDecoration(
            color: AppTheme.cardColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            border: Border.all(color: Colors.white.withOpacity(0.1)),
          ),
          padding: const EdgeInsets.all(24),
          height: MediaQuery.of(context).size.height * 0.6,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40, height: 4,
                  decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2)),
                ),
              ),
              const SizedBox(height: 24),
              Text(model.model.name, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text('${model.model.details.parameterSize} • ${model.model.details.quantizationLevel}', style: const TextStyle(color: Colors.white54, fontSize: 14)),
              const SizedBox(height: 24),
              const Text('METADATA', style: TextStyle(color: Colors.white38, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
              const SizedBox(height: 12),
              _buildMetaRow('Family', model.model.details.family),
              _buildMetaRow('Format', model.model.details.format),
              _buildMetaRow('Size', '${model.sizeGb.toStringAsFixed(2)} GB'),
              if (model.isLoaded)
                _buildMetaRow('VRAM Usage', '${model.vramGb.toStringAsFixed(2)} GB'),
              const SizedBox(height: 24),
              const Text('ACTIONS', style: TextStyle(color: Colors.white38, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
              const SizedBox(height: 12),
              ListTile(
                leading: const Icon(Icons.copy, color: AppTheme.blue),
                title: const Text('Copy Model Name', style: TextStyle(color: Colors.white)),
                onTap: () {},
                tileColor: Colors.white.withOpacity(0.05),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              const SizedBox(height: 8),
              ListTile(
                leading: const Icon(Icons.terminal, color: AppTheme.green),
                title: const Text('Copy API Payload', style: TextStyle(color: Colors.white)),
                onTap: () {},
                tileColor: Colors.white.withOpacity(0.05),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMetaRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.white54, fontSize: 14)),
          Text(value, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}
