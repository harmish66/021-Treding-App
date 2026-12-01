import 'package:material_ui/material_ui.dart';
import 'package:trading_021/app/router/app_router.dart';
import 'package:trading_021/core/constants/app_constants.dart';
import 'package:trading_021/core/theme/app_theme.dart';
import 'package:trading_021/features/splash/presentation/screens/splash_screen.dart';

/// Root MaterialApp configured with the centralized Material 3 light theme.
class TradingApp extends StatelessWidget {
  const TradingApp({super.key, this.showSplash = true});

  final bool showSplash;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      themeMode: ThemeMode.light,
      home: showSplash ? const SplashScreen() : const AppShell(),
    );
  }
}
