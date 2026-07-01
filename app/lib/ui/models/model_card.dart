import 'package:flutter/material.dart';
import 'package:orynthex_monitor/core/theme.dart';
import 'package:orynthex_monitor/data/model_repository.dart';
import 'package:orynthex_monitor/ui/widgets/glass_card.dart';

class ModelCard extends StatelessWidget {
  final EnrichedModel model;
  final bool isFavorite;
  final VoidCallback onFavoriteToggle;

  const ModelCard({
    super.key, 
    required this.model,
    required this.isFavorite,
    required this.onFavoriteToggle,
  });

  @override
  Widget build(BuildContext context) {
    final details = model.model.details;
    final isLoaded = model.isLoaded;
    
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: isLoaded ? AppTheme.green.withOpacity(0.1) : AppTheme.blue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isLoaded ? AppTheme.green.withOpacity(0.3) : Colors.white.withOpacity(0.1),
                  )
                ),
                child: Icon(Icons.memory, color: isLoaded ? AppTheme.green : AppTheme.blue),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      model.model.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${model.sizeGb.toStringAsFixed(1)} GB • ${details.parameterSize} • ${details.quantizationLevel}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.white54,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: Icon(
                  isFavorite ? Icons.star : Icons.star_border,
                  color: isFavorite ? AppTheme.orange : Colors.white24,
                ),
                onPressed: onFavoriteToggle,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (isLoaded)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppTheme.green.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppTheme.green.withOpacity(0.4)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: const BoxDecoration(
                          color: AppTheme.green,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'LOADED • ${model.vramGb.toStringAsFixed(1)}GB VRAM',
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.green,
                        ),
                      ),
                    ],
                  ),
                )
              else
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'NOT LOADED',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: Colors.white38,
                    ),
                  ),
                ),
              Row(
                children: [
                  IconButton(
                    icon: Icon(isLoaded ? Icons.stop_circle_outlined : Icons.play_circle_fill, 
                           color: isLoaded ? Colors.white54 : AppTheme.blue, size: 28),
                    onPressed: () {
                      // Trigger preload/unload
                    },
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                  const SizedBox(width: 16),
                  IconButton(
                    icon: const Icon(Icons.delete_outline, color: AppTheme.red, size: 24),
                    onPressed: () {
                      // Trigger delete
                    },
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              )
            ],
          )
        ],
      ),
    );
  }
}
