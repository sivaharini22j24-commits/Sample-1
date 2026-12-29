import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';
import 'package:skill_prerequisite_map/core/database/app_database.dart';
import 'package:skill_prerequisite_map/core/providers/app_providers.dart';
import 'package:skill_prerequisite_map/core/routing/app_router.dart';
import 'package:skill_prerequisite_map/core/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (kIsWeb) {
    databaseFactory = databaseFactoryFfiWeb;
  }

  final database = await AppDatabase.open();
  final onboardingCompleted = await AppDatabase.hasCompletedOnboarding(database);

  runApp(
    ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(database),
        onboardingCompletedProvider.overrideWithValue(onboardingCompleted),
      ],
      child: const SkillPrerequisiteMapApp(),
    ),
  );
}

class SkillPrerequisiteMapApp extends ConsumerWidget {
  const SkillPrerequisiteMapApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: 'Skill Prerequisite Map',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.system,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      routerConfig: router,
    );
  }
}
