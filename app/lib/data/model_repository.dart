import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:orynthex_monitor/providers/connection_provider.dart';
import 'package:orynthex_monitor/data/api_client.dart';
import 'package:orynthex_monitor/providers/dashboard_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class EnrichedModel {
  final OllamaModel model;
  final OllamaProcess? process;
  
  bool get isLoaded => process != null;
  double get sizeGb => model.size / (1024 * 1024 * 1024);
  double get vramGb => isLoaded ? (process!.sizeVram / (1024 * 1024 * 1024)) : 0;

  EnrichedModel({required this.model, this.process});
}

class ModelMetadataRepository {
  final ApiClient _apiClient;

  ModelMetadataRepository(Dio dio) : _apiClient = ApiClient(dio);

  Future<List<EnrichedModel>> getEnrichedModels() async {
    final modelsFuture = _apiClient.getModels();
    final runningFuture = _apiClient.getRunningModels();

    final results = await Future.wait([modelsFuture, runningFuture]);
    final models = results[0] as List<OllamaModel>;
    final running = results[1] as List<OllamaProcess>;

    return models.map((m) {
      OllamaProcess? matchedProcess;
      for (var p in running) {
        // Match strictly by digest if available and valid
        if (p.digest.isNotEmpty && m.digest.isNotEmpty && p.digest == m.digest) {
          matchedProcess = p;
          break;
        }
        
        // Match by precise name (normalizing :latest tags)
        final pNameBase = p.name.contains(':') ? p.name : '${p.name}:latest';
        final mNameBase = m.name.contains(':') ? m.name : '${m.name}:latest';
        
        if (pNameBase == mNameBase || p.model == m.name) {
          matchedProcess = p;
          break;
        }

        // Semantic fallback (handles local tagging quirks like gemma4 vs gemma:4b)
        if (p.details != null && 
            p.details!.family.isNotEmpty &&
            p.details!.family == m.details.family && 
            p.details!.parameterSize == m.details.parameterSize &&
            p.details!.quantizationLevel == m.details.quantizationLevel) {
          matchedProcess = p;
          break;
        }
      }

      return EnrichedModel(
        model: m,
        process: matchedProcess,
      );
    }).toList();
  }
}

final modelMetadataRepositoryProvider = Provider((ref) {
  return ModelMetadataRepository(ref.watch(dioProvider));
});

final enrichedModelsProvider = FutureProvider<List<EnrichedModel>>((ref) async {
  final repo = ref.watch(modelMetadataRepositoryProvider);
  return repo.getEnrichedModels();
});

class ModelsState {
  final List<EnrichedModel> allModels;
  final List<EnrichedModel> displayedModels;
  final String searchQuery;
  final String? filterBy; // 'Loaded', 'Unloaded', 'Favorites'
  final String sortBy; // 'Name', 'Size', 'VRAM Usage'
  final Set<String> favorites;

  ModelsState({
    this.allModels = const [],
    this.displayedModels = const [],
    this.searchQuery = '',
    this.filterBy,
    this.sortBy = 'Name',
    this.favorites = const {},
  });

  ModelsState copyWith({
    List<EnrichedModel>? allModels,
    List<EnrichedModel>? displayedModels,
    String? searchQuery,
    String? filterBy,
    String? sortBy,
    Set<String>? favorites,
  }) {
    return ModelsState(
      allModels: allModels ?? this.allModels,
      displayedModels: displayedModels ?? this.displayedModels,
      searchQuery: searchQuery ?? this.searchQuery,
      filterBy: filterBy != null ? (filterBy == 'Clear' ? null : filterBy) : this.filterBy,
      sortBy: sortBy ?? this.sortBy,
      favorites: favorites ?? this.favorites,
    );
  }
}

class ModelsNotifier extends StateNotifier<AsyncValue<ModelsState>> {
  final ModelMetadataRepository repo;
  Timer? _timer;

  ModelsNotifier(this.repo) : super(const AsyncValue.loading()) {
    _init();
    _timer = Timer.periodic(const Duration(seconds: 5), (_) => _poll());
  }

  Future<void> _init() async {
    try {
      final models = await repo.getEnrichedModels();
      final prefs = await SharedPreferences.getInstance();
      final favoritesList = prefs.getStringList('favorite_models') ?? [];
      
      final initialState = ModelsState(
        allModels: models,
        favorites: favoritesList.toSet(),
      );
      
      state = AsyncValue.data(_applyFilters(initialState));
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> _poll() async {
    if (state.valueOrNull == null) return;
    try {
      final models = await repo.getEnrichedModels();
      // Silently update to avoid rebuilding the loading spinner
      state = AsyncValue.data(_applyFilters(state.valueOrNull!.copyWith(allModels: models)));
    } catch (_) {
      // Ignore poll errors to prevent flashing error state
    }
  }

  Future<void> refresh() async {
    if (state.valueOrNull == null) return;
    try {
      final models = await repo.getEnrichedModels();
      state = AsyncValue.data(_applyFilters(state.valueOrNull!.copyWith(allModels: models)));
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  void setSearchQuery(String query) {
    if (state.valueOrNull == null) return;
    state = AsyncValue.data(_applyFilters(state.valueOrNull!.copyWith(searchQuery: query)));
  }

  void setFilter(String? filter) {
    if (state.valueOrNull == null) return;
    state = AsyncValue.data(_applyFilters(state.valueOrNull!.copyWith(filterBy: filter ?? 'Clear')));
  }

  void setSort(String sort) {
    if (state.valueOrNull == null) return;
    state = AsyncValue.data(_applyFilters(state.valueOrNull!.copyWith(sortBy: sort)));
  }

  Future<void> toggleFavorite(String modelName) async {
    if (state.valueOrNull == null) return;
    final currentState = state.valueOrNull!;
    final newFavorites = Set<String>.from(currentState.favorites);
    
    if (newFavorites.contains(modelName)) {
      newFavorites.remove(modelName);
    } else {
      newFavorites.add(modelName);
    }
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('favorite_models', newFavorites.toList());
    
    state = AsyncValue.data(_applyFilters(currentState.copyWith(favorites: newFavorites)));
  }

  ModelsState _applyFilters(ModelsState currentState) {
    var filtered = List<EnrichedModel>.from(currentState.allModels);

    // Filter
    if (currentState.filterBy == 'Loaded') {
      filtered = filtered.where((m) => m.isLoaded).toList();
    } else if (currentState.filterBy == 'Unloaded') {
      filtered = filtered.where((m) => !m.isLoaded).toList();
    } else if (currentState.filterBy == 'Favorites') {
      filtered = filtered.where((m) => currentState.favorites.contains(m.model.name)).toList();
    }

    // Search
    if (currentState.searchQuery.isNotEmpty) {
      final q = currentState.searchQuery.toLowerCase();
      filtered = filtered.where((m) => m.model.name.toLowerCase().contains(q)).toList();
    }

    // Sort
    if (currentState.sortBy == 'Name') {
      filtered.sort((a, b) => a.model.name.compareTo(b.model.name));
    } else if (currentState.sortBy == 'Size') {
      filtered.sort((a, b) => b.model.size.compareTo(a.model.size));
    } else if (currentState.sortBy == 'VRAM Usage') {
      filtered.sort((a, b) => b.vramGb.compareTo(a.vramGb));
    }

    return currentState.copyWith(displayedModels: filtered);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

final modelsNotifierProvider = StateNotifierProvider<ModelsNotifier, AsyncValue<ModelsState>>((ref) {
  final repo = ref.watch(modelMetadataRepositoryProvider);
  return ModelsNotifier(repo);
});
