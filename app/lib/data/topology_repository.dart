import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:orynthex_monitor/providers/connection_provider.dart';

class TopologyNode {
  final String id;
  final String type;
  final String label;
  final String status;

  TopologyNode({required this.id, required this.type, required this.label, required this.status});

  factory TopologyNode.fromJson(Map<String, dynamic> json) {
    return TopologyNode(
      id: json['id'],
      type: json['type'],
      label: json['label'],
      status: json['status'],
    );
  }
}

class TopologyEdge {
  final String source;
  final String target;
  final bool active;

  TopologyEdge({required this.source, required this.target, required this.active});

  factory TopologyEdge.fromJson(Map<String, dynamic> json) {
    return TopologyEdge(
      source: json['source'],
      target: json['target'],
      active: json['active'] ?? false,
    );
  }
}

class TopologyData {
  final List<TopologyNode> nodes;
  final List<TopologyEdge> edges;

  TopologyData({required this.nodes, required this.edges});

  factory TopologyData.fromJson(Map<String, dynamic> json) {
    return TopologyData(
      nodes: (json['nodes'] as List).map((x) => TopologyNode.fromJson(x)).toList(),
      edges: (json['edges'] as List).map((x) => TopologyEdge.fromJson(x)).toList(),
    );
  }
}

class TopologyRepository {
  final Dio _dio;
  TopologyRepository(this._dio);

  Future<TopologyData> getTopology() async {
    final res = await _dio.get('/topology/');
    return TopologyData.fromJson(res.data);
  }
}

final topologyRepositoryProvider = Provider((ref) {
  return TopologyRepository(ref.watch(dioProvider));
});

final topologyFutureProvider = FutureProvider((ref) async {
  return ref.watch(topologyRepositoryProvider).getTopology();
});
