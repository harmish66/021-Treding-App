import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trading_021/app/providers/app_providers.dart';
import 'package:trading_021/app/router/app_router.dart';
import 'package:trading_021/core/constants/app_constants.dart';
import 'package:trading_021/core/theme/app_theme.dart';
import 'package:trading_021/features/splash/presentation/screens/splash_screen.dart';

/// Root MaterialApp configured with centralized light/dark themes and Riverpod.
class TradingApp extends ConsumerWidget {
  const TradingApp({super.key, this.showSplash = true});

  final bool showSplash;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      home: showSplash ? const SplashScreen() : const AppShell(),
    );
  }
}
