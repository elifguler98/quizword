import 'package:flutter/material.dart';
import 'router.dart';
import 'theme/app_theme.dart';

class QuizWordApp extends StatelessWidget {
  const QuizWordApp({super.key});

  @override
  Widget build(BuildContext context) {
    final router = buildRouter();
    return MaterialApp.router(
      title: 'QuizWord',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      routerConfig: router,
    );
  }
}
