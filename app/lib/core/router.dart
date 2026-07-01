import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:orynthex_monitor/ui/dashboard/dashboard_screen.dart';
import 'package:orynthex_monitor/ui/live/live_screen.dart';
import 'package:orynthex_monitor/ui/models/models_screen.dart';
import 'package:orynthex_monitor/ui/devices/devices_screen.dart';
import 'package:orynthex_monitor/ui/devices/device_details_screen.dart';
import 'package:orynthex_monitor/ui/requests/requests_screen.dart';
import 'package:orynthex_monitor/ui/requests/request_details_screen.dart';
import 'package:orynthex_monitor/ui/logs/logs_screen.dart';
import 'package:orynthex_monitor/ui/settings/settings_screen.dart';
import 'package:orynthex_monitor/ui/server/server_controls_screen.dart';
import 'package:orynthex_monitor/ui/topology/topology_screen.dart';
import 'package:orynthex_monitor/ui/more/more_screen.dart';
import 'package:orynthex_monitor/ui/shell/app_shell.dart';
import 'package:orynthex_monitor/ui/onboarding/onboarding_screen.dart';
import 'package:orynthex_monitor/providers/connection_provider.dart';

class PlaceholderScreen extends StatelessWidget {
  final String title;
  const PlaceholderScreen({super.key, required this.title});
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: Text(title)), body: Center(child: Text(title)));
}

final _rootNavigatorKey = GlobalKey<NavigatorState>();

final goRouterProvider = Provider<GoRouter>((ref) {
  final isConfigured = ref.watch(connectionProvider.select((conn) => conn.isConfigured));
  
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/dashboard',
    redirect: (context, state) {
      if (!isConfigured && state.matchedLocation != '/onboarding') {
        return '/onboarding';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AppShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/dashboard',
                builder: (context, state) => const DashboardScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/live',
                builder: (context, state) => const LiveScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/models',
                builder: (context, state) => const ModelsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/requests',
                builder: (context, state) => const RequestsScreen(),
                routes: [
                  GoRoute(
                    path: ':id',
                    builder: (context, state) {
                      final idStr = state.pathParameters['id'];
                      final id = int.tryParse(idStr ?? '0') ?? 0;
                      return RequestDetailsScreen(requestId: id);
                    },
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/more',
                builder: (context, state) => const MoreScreen(),
                routes: [
                  GoRoute(
                    path: 'devices',
                    builder: (context, state) => const DevicesScreen(),
                    routes: [
                      GoRoute(
                        path: ':id',
                        builder: (context, state) {
                          final idStr = state.pathParameters['id'];
                          final id = int.tryParse(idStr ?? '0') ?? 0;
                          return DeviceDetailsScreen(deviceId: id);
                        },
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'logs',
                    builder: (context, state) => const LogsScreen(),
                  ),
                  GoRoute(
                    path: 'settings',
                    builder: (context, state) => const SettingsScreen(),
                  ),
                  GoRoute(
                    path: 'server',
                    builder: (context, state) => const ServerControlsScreen(),
                  ),
                  GoRoute(
                    path: 'topology',
                    builder: (context, state) => const TopologyScreen(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
});
