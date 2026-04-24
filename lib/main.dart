import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'constants/app_constants.dart';
import 'theme/app_theme.dart';
import 'providers/auth_provider.dart';
import 'screens/splash_screen.dart';
import 'screens/auth_screen.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const ProviderScope(child: ZappsApp()));
}

class ZappsApp extends ConsumerStatefulWidget {
  const ZappsApp({super.key});

  @override
  ConsumerState<ZappsApp> createState() => _ZappsAppState();
}

class _ZappsAppState extends ConsumerState<ZappsApp> {
  bool _splashShown = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await ref.read(authProvider.notifier).initSplash();
      setState(() => _splashShown = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);

    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: _buildHome(authState),
    );
  }

  Widget _buildHome(AuthState authState) {
    // Show splash screen first
    if (!_splashShown) {
      return SplashScreen(onDone: () {});
    }

    // Navigate based on auth state
    if (authState.isAuthenticated && authState.user != null) {
      return const HomeScreen();
    } else {
      return const AuthScreen();
    }
  }
}
