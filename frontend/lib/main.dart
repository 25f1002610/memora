import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:recall_frontend/core/router.dart';
import 'package:recall_frontend/core/theme/app_theme.dart';

void main() {
  runApp(
    const ProviderScope(
      child: RecallApp(),
    ),
  );
}

class RecallApp extends ConsumerWidget {
  const RecallApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'Recall',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      routerConfig: appRouter,
      debugShowCheckedModeBanner: false,
    );
  }
}
