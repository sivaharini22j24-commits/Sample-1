import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:skill_prerequisite_map/core/providers/app_providers.dart';
import 'package:skill_prerequisite_map/core/routing/app_shell.dart';
import 'package:skill_prerequisite_map/features/home/presentation/home_screen.dart';
import 'package:skill_prerequisite_map/features/learning_path/presentation/learning_path_screen.dart';
import 'package:skill_prerequisite_map/features/onboarding/presentation/onboarding_screen.dart';
import 'package:skill_prerequisite_map/features/progress/presentation/progress_screen.dart';
import 'package:skill_prerequisite_map/features/skill_map/presentation/skill_map_screen.dart';
import 'package:skill_prerequisite_map/features/skills/presentation/skill_detail_screen.dart';
import 'package:skill_prerequisite_map/features/skills/presentation/skills_screen.dart';

/// Centralized route paths for type-safe navigation across the app.
abstract final class AppRoutes {
  static const String onboarding = '/onboarding';
  static const String home = '/home';
  static const String skills = '/skills';
  static const String map = '/map';
  static const String progress = '/progress';
  static const String learningPath = '/learning-path';

  static String skillDetail(String id) => '$skills/$id';
  static String learningPathFor(String targetId) =>
      '$learningPath?target=${Uri.encodeComponent(targetId)}';
}

final _rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');
final _homeNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'home');
final _skillsNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'skills');
final _mapNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'map');
final _progressNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'progress');

/// Singleton GoRouter managed by Riverpod so it is never recreated on rebuild.
final appRouterProvider = Provider<GoRouter>((ref) {
  final onboardingCompleted = ref.read(onboardingCompletedProvider);

  final router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: onboardingCompleted ? AppRoutes.home : AppRoutes.onboarding,
    routes: [
      GoRoute(
        path: AppRoutes.onboarding,
        name: 'onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: AppRoutes.learningPath,
        name: 'learningPath',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => LearningPathScreen(
          initialTargetSkillId: state.uri.queryParameters['target'],
        ),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AppShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            navigatorKey: _homeNavigatorKey,
            routes: [
              GoRoute(
                path: AppRoutes.home,
                name: 'home',
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _skillsNavigatorKey,
            routes: [
              GoRoute(
                path: AppRoutes.skills,
                name: 'skills',
                builder: (context, state) => const SkillsScreen(),
                routes: [
                  GoRoute(
                    path: ':skillId',
                    name: 'skillDetail',
                    builder: (context, state) => SkillDetailScreen(
                      skillId: state.pathParameters['skillId']!,
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _mapNavigatorKey,
            routes: [
              GoRoute(
                path: AppRoutes.map,
                name: 'map',
                builder: (context, state) => const SkillMapScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _progressNavigatorKey,
            routes: [
              GoRoute(
                path: AppRoutes.progress,
                name: 'progress',
                builder: (context, state) => const ProgressScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );

  ref.onDispose(router.dispose);
  return router;
});
