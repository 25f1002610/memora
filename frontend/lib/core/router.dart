import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:recall_frontend/features/dashboard/dashboard_screen.dart';
import 'package:recall_frontend/features/auth/screens/login_screen.dart';
import 'package:recall_frontend/features/resources/screens/resource_detail_screen.dart';
import 'package:recall_frontend/features/projects/screens/project_detail_screen.dart';
import 'package:recall_frontend/features/review/screens/daily_review_screen.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (BuildContext context, GoRouterState state) {
        return const DashboardScreen();
      },
    ),
    GoRoute(
      path: '/login',
      builder: (BuildContext context, GoRouterState state) {
        return const LoginScreen();
      },
    ),
    GoRoute(
      path: '/resources/:id',
      builder: (BuildContext context, GoRouterState state) {
        final idStr = state.pathParameters['id']!;
        return ResourceDetailScreen(resourceId: int.parse(idStr));
      },
    ),
    GoRoute(
      path: '/projects/:id',
      builder: (BuildContext context, GoRouterState state) {
        final idStr = state.pathParameters['id']!;
        return ProjectDetailScreen(projectId: int.parse(idStr));
      },
    ),
    GoRoute(
      path: '/review',
      builder: (BuildContext context, GoRouterState state) {
        return const DailyReviewScreen();
      },
    ),
  ],
);
