import 'package:material_ui/material_ui.dart';

import 'features/history/history_screen.dart';
import 'features/home/home_screen.dart';
import 'features/onboarding/onboarding_screen.dart';
import 'features/setup_guide/setup_guide_screen.dart';
import 'features/settings/settings_screen.dart';
import 'features/workout/summary_screen.dart';
import 'features/workout/workout_screen.dart';

/// All route names live here so screens never need to hard-code strings.
abstract final class AppRoutes {
  static const String home = '/';
  static const String cameraPreview = '/camera-preview';
  static const String setupGuide = '/setup-guide';
  static const String summary = '/summary';
  static const String history = '/history';
  static const String settings = '/settings';
  static const String onboarding = '/onboarding';
}

/// Root widget: Material 3, dark by default, gym-readable touch targets.
class FormCoachApp extends StatelessWidget {
  const FormCoachApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FormCoach',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.dark,
      theme: _darkTheme,
      darkTheme: _darkTheme,
      initialRoute: AppRoutes.home,
      routes: <String, WidgetBuilder>{
        AppRoutes.home: (_) => const HomeScreen(),
        AppRoutes.cameraPreview: (_) => const WorkoutScreen(),
        AppRoutes.setupGuide: (_) => const SetupGuideScreen(),
        AppRoutes.summary: (_) => const SummaryScreen(),
        AppRoutes.history: (_) => const HistoryScreen(),
        AppRoutes.settings: (_) => const SettingsScreen(),
        AppRoutes.onboarding: (_) => const OnboardingScreen(),
      },
    );
  }
}

final ThemeData _darkTheme = ThemeData(
  useMaterial3: true,
  brightness: Brightness.dark,
  colorScheme: ColorScheme.fromSeed(
    seedColor: Colors.teal,
    brightness: Brightness.dark,
  ),
  materialTapTargetSize: MaterialTapTargetSize.padded,
  appBarTheme: const AppBarTheme(centerTitle: true),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      minimumSize: const Size.fromHeight(56),
      textStyle: const TextStyle(fontSize: 18),
    ),
  ),
);
