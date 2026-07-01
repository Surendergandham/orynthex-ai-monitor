import 'package:flutter/material.dart';
import 'package:orynthex_monitor/core/theme.dart';
import 'package:orynthex_monitor/data/log_repository.dart';

class LogCard extends StatefulWidget {
  final SystemLogItem log;

  const LogCard({super.key, required this.log});

  @override
  State<LogCard> createState() => _LogCardState();
}

class _LogCardState extends State<LogCard> {
  bool _expanded = false;

  Color _getLevelColor() {
    switch (widget.log.level) {
      case 'ERROR': return AppTheme.red;
      case 'WARNING': return AppTheme.orange;
      case 'SUCCESS': return AppTheme.green;
      case 'DEBUG': return Colors.white38;
      default: return AppTheme.blue;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _getLevelColor();
    return InkWell(
      onTap: widget.log.metadataJson != null ? () {
        setState(() => _expanded = !_expanded);
      } : null,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: Colors.white.withOpacity(0.05))),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 80,
                  child: Text(
                    widget.log.timestamp.toLocal().toString().substring(11, 19),
                    style: const TextStyle(color: Colors.white38, fontFamily: 'monospace', fontSize: 12),
                  ),
                ),
                Container(
                  width: 6, height: 6,
                  margin: const EdgeInsets.only(top: 4, right: 12),
                  decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text('[${widget.log.source}]', style: TextStyle(color: color.withOpacity(0.8), fontFamily: 'monospace', fontSize: 12, fontWeight: FontWeight.bold)),
                          const SizedBox(width: 8),
                          if (widget.log.metadataJson != null)
                            const Icon(Icons.data_object, size: 12, color: Colors.white24),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.log.message,
                        style: const TextStyle(color: Colors.white, fontFamily: 'monospace', fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (_expanded && widget.log.metadataJson != null)
              Padding(
                padding: const EdgeInsets.only(left: 98.0, top: 12.0),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.black26,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.white.withOpacity(0.05)),
                  ),
                  child: Text(
                    widget.log.metadataJson!,
                    style: const TextStyle(color: AppTheme.green, fontFamily: 'monospace', fontSize: 11),
                  ),
                ),
              )
          ],
        ),
      ),
    );
  }
}
