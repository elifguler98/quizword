import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../features/home/presentation/pages/splash_page.dart';
import '../features/home/presentation/pages/home_page.dart';
import '../features/quiz/presentation/pages/quiz_page.dart';
import '../features/words/presentation/pages/word_editor_page.dart';
import '../features/stats/presentation/pages/stats_page.dart';

sealed class AppRoutes {
  static const splash = '/';
  static const home = '/home';
  static const quiz = '/quiz';
  static const words = '/words';
  static const stats = '/stats';
}

GoRouter buildRouter() {
  return GoRouter(
    initialLocation: AppRoutes.splash,
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashPage(),
      ),
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => const HomePage(),
      ),
      GoRoute(
        path: AppRoutes.quiz,
        builder: (context, state) => const QuizPage(),
      ),
      GoRoute(
        path: AppRoutes.words,
        builder: (context, state) => const WordEditorPage(),
      ),
      GoRoute(
        path: AppRoutes.stats,
        builder: (context, state) => const StatsPage(),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text('Sayfa bulunamadı: ${state.uri}'),
        ),
      ),
    ),
  );
}
