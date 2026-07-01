import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:orynthex_monitor/core/theme.dart';
import 'package:orynthex_monitor/data/topology_repository.dart';

class TopologyScreen extends ConsumerStatefulWidget {
  const TopologyScreen({super.key});

  @override
  ConsumerState<TopologyScreen> createState() => _TopologyScreenState();
}

class _TopologyScreenState extends ConsumerState<TopologyScreen> with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  final TransformationController _transformController = TransformationController();

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat();
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Center the graph initially
      final size = MediaQuery.of(context).size;
      _transformController.value = Matrix4.identity()
        ..translate(size.width / 2, size.height / 2)
        ..scale(0.8);
    });
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _transformController.dispose();
    super.dispose();
  }

  void _resetZoom() {
    final size = MediaQuery.of(context).size;
    _transformController.value = Matrix4.identity()
      ..translate(size.width / 2, size.height / 2)
      ..scale(0.8);
  }

  @override
  Widget build(BuildContext context) {
    final asyncData = ref.watch(topologyFutureProvider);

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Network Topology', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.5)),
        backgroundColor: Colors.transparent,
        actions: [
          IconButton(icon: const Icon(Icons.center_focus_strong), onPressed: _resetZoom),
          IconButton(icon: const Icon(Icons.refresh), onPressed: () => ref.refresh(topologyFutureProvider)),
        ],
      ),
      body: asyncData.when(
        data: (data) {
          if (data.nodes.isEmpty) return const Center(child: Text('No topology data'));
          
          return GestureDetector(
            onDoubleTap: _resetZoom,
            child: InteractiveViewer(
              transformationController: _transformController,
              minScale: 0.1,
              maxScale: 4.0,
              constrained: false,
              child: AnimatedBuilder(
                animation: _pulseController,
                builder: (context, child) {
                  return CustomPaint(
                    size: const Size(2000, 2000), // Large canvas that viewer pans across
                    painter: TopologyPainter(data, _pulseController.value),
                  );
                }
              ),
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => Center(child: Text('Error: $e')),
      ),
    );
  }
}

class TopologyPainter extends CustomPainter {
  final TopologyData data;
  final double pulseValue;

  TopologyPainter(this.data, this.pulseValue);

  @override
  void paint(Canvas canvas, Size size) {
    final center = const Offset(0, 0); // We translate via InteractiveViewer, so canvas center is 0,0 relative to Transform
    final double r1 = 200.0; // Device ring
    final double r2 = 350.0; // App ring

    final serverNode = data.nodes.firstWhere((n) => n.type == 'server', orElse: () => TopologyNode(id: 's', type: 'server', label: 'Server', status: 'online'));
    final devices = data.nodes.where((n) => n.type == 'device').toList();
    final apps = data.nodes.where((n) => n.type == 'app').toList();

    // Calculate deterministic positions
    Map<String, Offset> nodePositions = {};
    nodePositions[serverNode.id] = center;

    if (devices.isNotEmpty) {
      final double angleStep = (2 * pi) / devices.length;
      for (int i = 0; i < devices.length; i++) {
        final d = devices[i];
        final theta = i * angleStep;
        final pos = Offset(r1 * cos(theta), r1 * sin(theta));
        nodePositions[d.id] = pos;

        // Find apps connected to this device
        final connectedEdges = data.edges.where((e) => e.target == d.id).toList();
        if (connectedEdges.isNotEmpty) {
          final double subAngleSpread = pi / 4;
          final double startTheta = theta - (subAngleSpread / 2);
          final double subAngleStep = connectedEdges.length > 1 ? subAngleSpread / (connectedEdges.length - 1) : 0;
          
          for (int j = 0; j < connectedEdges.length; j++) {
            final appEdge = connectedEdges[j];
            final appNode = apps.firstWhere((a) => a.id == appEdge.source, orElse: () => TopologyNode(id: '', type: 'app', label: '', status: ''));
            if (appNode.id.isNotEmpty) {
              final appTheta = startTheta + (j * subAngleStep);
              final appPos = Offset(r2 * cos(appTheta), r2 * sin(appTheta));
              nodePositions[appNode.id] = appPos;
            }
          }
        }
      }
    }

    // Draw Edges
    final edgePaint = Paint()
      ..color = Colors.white.withOpacity(0.1)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
      
    final activeEdgePaint = Paint()
      ..color = AppTheme.blue.withOpacity(0.5)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    for (final edge in data.edges) {
      final sourcePos = nodePositions[edge.source];
      final targetPos = nodePositions[edge.target];
      if (sourcePos != null && targetPos != null) {
        final p = edge.active ? activeEdgePaint : edgePaint;
        
        // Draw bezier curve for futuristic feel
        final path = Path();
        path.moveTo(sourcePos.dx, sourcePos.dy);
        
        // Control point midway, slightly offset radially
        final midX = (sourcePos.dx + targetPos.dx) / 2;
        final midY = (sourcePos.dy + targetPos.dy) / 2;
        final dist = sqrt(pow(targetPos.dx - sourcePos.dx, 2) + pow(targetPos.dy - sourcePos.dy, 2));
        
        // Slight curve multiplier based on distance
        final cx = midX - (targetPos.dy - sourcePos.dy) * 0.1;
        final cy = midY + (targetPos.dx - sourcePos.dx) * 0.1;
        
        path.quadraticBezierTo(cx, cy, targetPos.dx, targetPos.dy);
        canvas.drawPath(path, p);

        // Particle animation if active
        if (edge.active) {
          final particlePaint = Paint()..color = AppTheme.blue..style = PaintingStyle.fill;
          final pathMetrics = path.computeMetrics().first;
          final metricDist = pathMetrics.length;
          
          // Use pulseValue (0 to 1) to animate a particle along the path
          final extract = pathMetrics.getTangentForOffset(metricDist * pulseValue);
          if (extract != null) {
            canvas.drawCircle(extract.position, 4, particlePaint);
            canvas.drawCircle(extract.position, 8, particlePaint..color = AppTheme.blue.withOpacity(0.3));
          }
        }
      }
    }

    // Draw Nodes
    for (final node in data.nodes) {
      final pos = nodePositions[node.id];
      if (pos == null) continue;

      final isServer = node.type == 'server';
      final isDevice = node.type == 'device';
      final isOnline = node.status == 'online';

      final radius = isServer ? 40.0 : (isDevice ? 30.0 : 20.0);
      final color = isOnline ? (isServer ? AppTheme.green : AppTheme.blue) : Colors.white24;

      // Glow effect
      if (isOnline) {
        final glowPaint = Paint()
          ..color = color.withOpacity(0.2 + 0.1 * sin(pulseValue * 2 * pi))
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 20);
        canvas.drawCircle(pos, radius + 10, glowPaint);
      }

      // Glass background
      final bgPaint = Paint()
        ..color = Colors.black87
        ..style = PaintingStyle.fill;
      canvas.drawCircle(pos, radius, bgPaint);

      // Border
      final borderPaint = Paint()
        ..color = color
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke;
      canvas.drawCircle(pos, radius, borderPaint);

      // Icon
      final iconData = isServer ? Icons.hub : (isDevice ? Icons.laptop_mac : Icons.apps);
      final iconStr = String.fromCharCode(iconData.codePoint);
      final textStyle = TextStyle(
        color: color,
        fontSize: radius,
        fontFamily: iconData.fontFamily,
        package: iconData.fontPackage,
      );
      final textSpan = TextSpan(text: iconStr, style: textStyle);
      final textPainter = TextPainter(
        text: textSpan,
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();
      textPainter.paint(canvas, Offset(pos.dx - textPainter.width / 2, pos.dy - textPainter.height / 2));

      // Label below node
      final labelStyle = const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold);
      final labelSpan = TextSpan(text: node.label, style: labelStyle);
      final labelPainter = TextPainter(
        text: labelSpan,
        textDirection: TextDirection.ltr,
        textAlign: TextAlign.center,
      );
      labelPainter.layout();
      
      // Draw label background pill
      final labelRect = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(pos.dx, pos.dy + radius + 16), width: labelPainter.width + 12, height: labelPainter.height + 6),
        const Radius.circular(12)
      );
      canvas.drawRRect(labelRect, Paint()..color = Colors.black54);
      canvas.drawRRect(labelRect, Paint()..color = Colors.white.withOpacity(0.1)..style = PaintingStyle.stroke);
      
      labelPainter.paint(canvas, Offset(pos.dx - labelPainter.width / 2, pos.dy + radius + 13));
    }
  }

  @override
  bool shouldRepaint(TopologyPainter oldDelegate) {
    return oldDelegate.pulseValue != pulseValue || oldDelegate.data != data;
  }
}
