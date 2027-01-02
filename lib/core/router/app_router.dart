import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/instruments/screens/instrument_selection_screen.dart';
import '../../features/songs/screens/song_list_screen.dart';
import '../../features/player/screens/notation_performance_screen.dart';
import '../../features/editor/screens/notation_editor_screen.dart';
import '../../features/auth/screens/auth_screen.dart';
import '../../features/dashboard/screens/dashboard_screen.dart';
import '../../features/dashboard/screens/notation_history_screen.dart';
import '../../features/landing/screens/landing_screen.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  redirect: (context, state) async {
    final prefs = await SharedPreferences.getInstance();
    final isLoggedIn = prefs.getString('user_email') != null &&
        prefs.getString('user_email')!.isNotEmpty;
    final location = state.matchedLocation;
    final isPublicRoute = location == '/' || location == '/auth';

    if (!isLoggedIn && !isPublicRoute) {
      return '/';
    }
    if (isLoggedIn && isPublicRoute) {
      return '/dashboard';
    }
    return null;
  },
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const LandingScreen(),
    ),
    GoRoute(
      path: '/auth',
      builder: (context, state) {
        final mode = state.uri.queryParameters['mode'];
        return AuthScreen(initialSignUpMode: mode == 'register');
      },
    ),
    GoRoute(
      path: '/dashboard',
      builder: (context, state) => const DashboardScreen(),
    ),
    GoRoute(
      path: '/instruments',
      builder: (context, state) => const InstrumentSelectionScreen(),
    ),
    GoRoute(
      path: '/songs',
      builder: (context, state) => const SongListScreen(),
    ),
    GoRoute(
      path: '/history',
      builder: (context, state) => const NotationHistoryScreen(),
    ),
    GoRoute(
      path: '/song/:id/view',
      builder: (context, state) {
        final id = state.pathParameters['id']!;
        return NotationPerformanceScreen(songId: id);
      },
    ),
    GoRoute(
      path: '/song/:id/edit',
      builder: (context, state) {
        final id = state.pathParameters['id']!;
        return NotationEditorScreen(songId: id);
      },
    ),
  ],
  errorBuilder: (context, state) => Scaffold(
    body: Center(
      child: Text('Page not found: ${state.error}'),
    ),
  ),
);
