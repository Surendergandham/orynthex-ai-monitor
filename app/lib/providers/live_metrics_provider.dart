import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:orynthex_monitor/providers/connection_provider.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:orynthex_monitor/data/api_client.dart';

import 'package:orynthex_monitor/data/time_series_repository.dart';

enum TimeRange { m1, m5, m15, h1, h24, d7, d30 }

extension TimeRangeExtension on TimeRange {
  Duration get duration {
    switch (this) {
      case TimeRange.m1: return const Duration(minutes: 1);
      case TimeRange.m5: return const Duration(minutes: 5);
      case TimeRange.m15: return const Duration(minutes: 15);
      case TimeRange.h1: return const Duration(hours: 1);
      case TimeRange.h24: return const Duration(hours: 24);
      case TimeRange.d7: return const Duration(days: 7);
      case TimeRange.d30: return const Duration(days: 30);
    }
  }

  Duration get bucketSize {
    switch (this) {
      case TimeRange.m1: return const Duration(seconds: 0); // No decimation
      case TimeRange.m5: return const Duration(seconds: 5);
      case TimeRange.m15: return const Duration(seconds: 15);
      case TimeRange.h1: return const Duration(minutes: 1);
      case TimeRange.h24: return const Duration(minutes: 5);
      case TimeRange.d7: return const Duration(hours: 1);
      case TimeRange.d30: return const Duration(hours: 6);
    }
  }
}

class LiveMetricsBuffer {
  final List<MetricSnapshot> realtimeBuffer;
  final MetricSnapshot? latest;

  LiveMetricsBuffer({this.realtimeBuffer = const [], this.latest});

  LiveMetricsBuffer add(MetricSnapshot snapshot, Duration maxKeep) {
    final newBuffer = List<MetricSnapshot>.from(realtimeBuffer)..add(snapshot);
    final cutoff = snapshot.timestamp.subtract(maxKeep);
    newBuffer.removeWhere((m) => m.timestamp.isBefore(cutoff));
    return LiveMetricsBuffer(realtimeBuffer: newBuffer, latest: snapshot);
  }
}

class LiveMetricsNotifier extends StateNotifier<AsyncValue<LiveMetricsBuffer>> {
  WebSocketChannel? _channel;
  final String wsUrl;
  
  TimeRange timeRange = TimeRange.m1;
  AggregationStrategy strategy = AggregationStrategy.average;
  
  DateTime? _lastUpdate;
  int get secondsSinceLastUpdate => _lastUpdate != null ? DateTime.now().difference(_lastUpdate!).inSeconds : 0;

  LiveMetricsNotifier(this.wsUrl) : super(const AsyncValue.loading()) {
    _connect();
  }

  void setTimeRange(TimeRange tr) {
    timeRange = tr;
    // In the future, fetch historical REST data here for > 1m ranges
  }

  void setAggregationStrategy(AggregationStrategy strat) {
    strategy = strat;
  }

  void _connect() {
    try {
      final uri = Uri.parse('$wsUrl/ws/metrics');
      _channel = WebSocketChannel.connect(uri);

      _channel!.stream.listen((message) {
        final Map<String, dynamic> data = jsonDecode(message);
        data['timestamp'] = DateTime.now().toIso8601String();
        final snapshot = MetricSnapshot.fromJson(data);
        
        _lastUpdate = DateTime.now();
        final currentBuffer = state.valueOrNull ?? LiveMetricsBuffer();
        state = AsyncValue.data(currentBuffer.add(snapshot, timeRange.duration));
      }, onError: (error) {
        state = AsyncValue.error(error, StackTrace.current);
        _reconnect();
      }, onDone: () {
        _reconnect();
      });
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      _reconnect();
    }
  }

  void _reconnect() {
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        _connect();
      }
    });
  }
  
  List<MetricSnapshot> getDecimatedData() {
    if (state.valueOrNull == null) return [];
    return TimeSeriesRepository.decimate(
      state.valueOrNull!.realtimeBuffer, 
      timeRange.bucketSize, 
      strategy
    );
  }

  String exportCsv() {
    if (state.valueOrNull == null) return "";
    final data = state.valueOrNull!.realtimeBuffer;
    final buffer = StringBuffer();
    buffer.writeln("Timestamp,CPU,RAM,GPU,VRAM,Temp,Power,Rx_KBps,Tx_KBps");
    for (var m in data) {
      buffer.writeln("${m.timestamp.toIso8601String()},${m.cpuPercent},${m.ramPercent},${m.gpuPercent},${m.vramPercent},${m.temperature},${m.powerDrawWatts},${m.networkRxKbps},${m.networkTxKbps}");
    }
    return buffer.toString();
  }

  String exportJson() {
    // Placeholder implementation for JSON export
    return "{}";
  }

  @override
  void dispose() {
    _channel?.sink.close();
    super.dispose();
  }
}

final liveMetricsProvider = StateNotifierProvider<LiveMetricsNotifier, AsyncValue<LiveMetricsBuffer>>((ref) {
  final conn = ref.watch(connectionProvider);
  return LiveMetricsNotifier(conn.websocketUrl);
});
