import 'package:flutter/material.dart';
import 'database/app_database.dart';
import 'screens/splash_screen.dart';
import 'services/settings_service.dart';
import 'theme/app_colors.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SettingsService.instance.load();
  final db = AppDatabase();
  runApp(MyApp(db: db));
}

class MyApp extends StatelessWidget {
  final AppDatabase db;
  const MyApp({super.key, required this.db});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: SettingsService.instance,
      builder: (context, _) {
        final lightScheme = ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          brightness: Brightness.light,
        ).copyWith(
          primary: AppColors.primary,
          onPrimary: AppColors.onPrimary,
          secondary: AppColors.primaryHover,
          onSecondary: AppColors.onPrimary,
          secondaryContainer: AppColors.accent,
          onSecondaryContainer: AppColors.textPrimary,
          surface: AppColors.surface,
          onSurface: AppColors.textPrimary,
          onSurfaceVariant: AppColors.textSecondary,
          outline: const Color(0xFFD6D3D1),
        );
        final darkScheme = ColorScheme.fromSeed(
          seedColor: AppColors.darkPrimary,
          brightness: Brightness.dark,
        ).copyWith(
          primary: AppColors.darkPrimary,
          onPrimary: AppColors.darkOnPrimary,
          secondary: AppColors.primary,
          onSecondary: AppColors.onPrimary,
          secondaryContainer: AppColors.darkPrimaryContainer,
          onSecondaryContainer: AppColors.darkTextPrimary,
          surface: AppColors.darkSurface,
          onSurface: AppColors.darkTextPrimary,
          onSurfaceVariant: AppColors.darkTextSecondary,
          outline: const Color(0xFF57504C),
        );

        return MaterialApp(
          title: 'Khatmilku',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            useMaterial3: true,
            colorScheme: lightScheme,
            scaffoldBackgroundColor: AppColors.background,
            cardColor: AppColors.surface,
            appBarTheme: const AppBarTheme(
              backgroundColor: AppColors.background,
              foregroundColor: AppColors.textPrimary,
              surfaceTintColor: Colors.transparent,
            ),
            dividerColor: const Color(0xFFE7E5E4),
            elevatedButtonTheme: ElevatedButtonThemeData(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.onPrimary,
              ),
            ),
            filledButtonTheme: FilledButtonThemeData(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.onPrimary,
              ),
            ),
            progressIndicatorTheme: const ProgressIndicatorThemeData(color: AppColors.primary),
            snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
          ),
          darkTheme: ThemeData(
            useMaterial3: true,
            colorScheme: darkScheme,
            scaffoldBackgroundColor: AppColors.darkBackground,
            cardColor: AppColors.darkSurface,
            appBarTheme: const AppBarTheme(
              backgroundColor: AppColors.darkBackground,
              foregroundColor: AppColors.darkTextPrimary,
              surfaceTintColor: Colors.transparent,
            ),
            dividerColor: const Color(0xFF3A332F),
            elevatedButtonTheme: ElevatedButtonThemeData(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.darkPrimary,
                foregroundColor: AppColors.darkOnPrimary,
              ),
            ),
            filledButtonTheme: FilledButtonThemeData(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.darkPrimary,
                foregroundColor: AppColors.darkOnPrimary,
              ),
            ),
            progressIndicatorTheme: const ProgressIndicatorThemeData(color: AppColors.darkPrimary),
            snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
          ),
          themeMode: SettingsService.instance.themeMode,
          home: SplashScreen(db: db),
        );
      },
    );
  }
}
