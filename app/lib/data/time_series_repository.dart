import 'package:orynthex_monitor/data/api_client.dart';

enum AggregationStrategy { average, minimum, maximum }

class TimeSeriesRepository {
  static List<MetricSnapshot> decimate(
    List<MetricSnapshot> rawData, 
    Duration bucketSize, 
    AggregationStrategy strategy
  ) {
    if (rawData.isEmpty) return [];
    
    final sortedData = List<MetricSnapshot>.from(rawData)
      ..sort((a, b) => a.timestamp.compareTo(b.timestamp));

    final startTime = sortedData.first.timestamp;
    final endTime = sortedData.last.timestamp;
    
    if (endTime.difference(startTime) <= bucketSize || bucketSize.inSeconds == 0) {
      return sortedData; // No decimation needed
    }

    final List<MetricSnapshot> decimated = [];
    DateTime currentBucketStart = startTime;
    List<MetricSnapshot> currentBucket = [];

    for (final snapshot in sortedData) {
      if (snapshot.timestamp.isBefore(currentBucketStart.add(bucketSize))) {
        currentBucket.add(snapshot);
      } else {
        if (currentBucket.isNotEmpty) {
          decimated.add(_aggregate(currentBucket, strategy, currentBucketStart));
        }
        while (snapshot.timestamp.isAfter(currentBucketStart.add(bucketSize)) || snapshot.timestamp.isAtSameMomentAs(currentBucketStart.add(bucketSize))) {
           currentBucketStart = currentBucketStart.add(bucketSize);
        }
        currentBucket = [snapshot];
      }
    }
    
    if (currentBucket.isNotEmpty) {
      decimated.add(_aggregate(currentBucket, strategy, currentBucketStart));
    }
    
    return decimated;
  }

  static MetricSnapshot _aggregate(List<MetricSnapshot> bucket, AggregationStrategy strategy, DateTime timestamp) {
    if (bucket.length == 1) {
      return MetricSnapshot(
        cpuPercent: bucket[0].cpuPercent,
        ramPercent: bucket[0].ramPercent,
        ramUsedGb: bucket[0].ramUsedGb,
        ramTotalGb: bucket[0].ramTotalGb,
        gpuPercent: bucket[0].gpuPercent,
        vramPercent: bucket[0].vramPercent,
        vramUsedGb: bucket[0].vramUsedGb,
        vramTotalGb: bucket[0].vramTotalGb,
        temperature: bucket[0].temperature,
        powerDrawWatts: bucket[0].powerDrawWatts,
        networkRxKbps: bucket[0].networkRxKbps,
        networkTxKbps: bucket[0].networkTxKbps,
        totalBytesReceived: bucket[0].totalBytesReceived,
        totalBytesSent: bucket[0].totalBytesSent,
        timestamp: timestamp,
      );
    }

    double getAggr(double Function(MetricSnapshot) selector) {
      final values = bucket.map(selector);
      switch (strategy) {
        case AggregationStrategy.average:
          return values.reduce((a, b) => a + b) / values.length;
        case AggregationStrategy.maximum:
          return values.reduce((a, b) => a > b ? a : b);
        case AggregationStrategy.minimum:
          return values.reduce((a, b) => a < b ? a : b);
      }
    }

    return MetricSnapshot(
      cpuPercent: getAggr((s) => s.cpuPercent),
      ramPercent: getAggr((s) => s.ramPercent),
      ramUsedGb: getAggr((s) => s.ramUsedGb),
      ramTotalGb: getAggr((s) => s.ramTotalGb),
      gpuPercent: getAggr((s) => s.gpuPercent),
      vramPercent: getAggr((s) => s.vramPercent),
      vramUsedGb: getAggr((s) => s.vramUsedGb),
      vramTotalGb: getAggr((s) => s.vramTotalGb),
      temperature: getAggr((s) => s.temperature),
      powerDrawWatts: getAggr((s) => s.powerDrawWatts),
      networkRxKbps: getAggr((s) => s.networkRxKbps),
      networkTxKbps: getAggr((s) => s.networkTxKbps),
      totalBytesReceived: bucket.map((s) => s.totalBytesReceived).reduce((a, b) => a > b ? a : b),
      totalBytesSent: bucket.map((s) => s.totalBytesSent).reduce((a, b) => a > b ? a : b),
      timestamp: timestamp,
    );
  }
}
