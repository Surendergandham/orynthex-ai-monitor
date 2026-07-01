import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:orynthex_monitor/core/theme.dart';
import 'package:orynthex_monitor/providers/live_metrics_provider.dart';

class AppShell extends ConsumerWidget {
  final StatefulNavigationShell navigationShell;

  const AppShell({super.key, required this.navigationShell});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      extendBody: true,
      body: _AnimatedBranchContainer(
        currentIndex: navigationShell.currentIndex,
        children: navigationShell.children,
      ),
      bottomNavigationBar: _buildFloatingBottomNav(context, ref),
    );
  }

  Widget _buildFloatingBottomNav(BuildContext context, WidgetRef ref) {
    final liveMetricsAsync = ref.watch(liveMetricsWebSocketProvider);
    final bool isOnline = liveMetricsAsync.hasValue && !liveMetricsAsync.hasError;

    return Padding(
      padding: const EdgeInsets.only(left: 16.0, right: 16.0, bottom: 24.0),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(35),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(
            height: 70,
            decoration: BoxDecoration(
              color: AppTheme.cardColor.withOpacity(0.55),
              borderRadius: BorderRadius.circular(35),
              border: Border.all(
                color: Colors.white.withOpacity(0.12),
                width: 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.4),
                  blurRadius: 30,
                  spreadRadius: 5,
                  offset: const Offset(0, 15),
                )
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildNavItem(0, Icons.dashboard_outlined, Icons.dashboard, 'Dashboard'),
                _buildNavItem(1, Icons.show_chart, Icons.show_chart, 'Live'),
                _buildNavItem(2, Icons.memory_outlined, Icons.memory, 'Models'),
                _buildNavItem(3, Icons.analytics_outlined, Icons.analytics, 'Requests'),
                _buildNavItem(4, Icons.more_horiz, Icons.more_horiz, 'More', isOnline: isOnline),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, IconData activeIcon, String label, {bool? isOnline}) {
    final bool isSelected = navigationShell.currentIndex == index;
    final color = isSelected ? AppTheme.blue : Colors.white54;

    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        navigationShell.goBranch(
          index,
          initialLocation: index == navigationShell.currentIndex,
        );
      },
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutQuart,
        padding: EdgeInsets.symmetric(horizontal: isSelected ? 16 : 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.blue.withOpacity(0.15) : Colors.transparent,
          borderRadius: BorderRadius.circular(25),
        ),
        child: Stack(
          alignment: Alignment.topRight,
          clipBehavior: Clip.none,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedScale(
                  scale: isSelected ? 1.1 : 1.0,
                  duration: const Duration(milliseconds: 250),
                  child: Icon(
                    isSelected ? activeIcon : icon,
                    color: color,
                    size: 24,
                  ),
                ),
                if (isSelected) ...[
                  const SizedBox(width: 8),
                  Text(
                    label,
                    style: TextStyle(
                      color: color,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  )
                ]
              ],
            ),
            if (isOnline != null && !isSelected)
              Positioned(
                right: -2,
                top: -2,
                child: Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: isOnline ? AppTheme.green : AppTheme.red,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppTheme.cardColor, width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: isOnline ? AppTheme.green.withOpacity(0.6) : AppTheme.red.withOpacity(0.6),
                        blurRadius: 6,
                        spreadRadius: 1,
                      )
                    ]
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _AnimatedBranchContainer extends StatelessWidget {
  const _AnimatedBranchContainer({
    required this.currentIndex,
    required this.children,
  });

  final int currentIndex;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: children.asMap().entries.map((entry) {
        final int index = entry.key;
        final Widget child = entry.value;

        return AnimatedOpacity(
          opacity: index == currentIndex ? 1.0 : 0.0,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
          child: IgnorePointer(
            ignoring: index != currentIndex,
            child: TickerMode(
              enabled: index == currentIndex,
              child: AnimatedScale(
                scale: index == currentIndex ? 1.0 : 0.96,
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOutCubic,
                child: child,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
