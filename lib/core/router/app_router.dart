import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/instruments/screens/instrument_selection_screen.dart';
import '../../features/songs/screens/song_list_screen.dart';
import '../../features/player/screens/notation_performance_screen.dart';
import '../../features/editor/screens/notation_editor_screen.dart';
import '../../features/auth/screens/auth_screen.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/auth',
      builder: (context, state) => const AuthScreen(),
    ),
    GoRoute(
      path: '/',
      builder: (context, state) => const InstrumentSelectionScreen(),
    ),
    GoRoute(
      path: '/songs',
      builder: (context, state) => const SongListScreen(),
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
