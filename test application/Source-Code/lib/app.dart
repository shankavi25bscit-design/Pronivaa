import 'package:flutter/material.dart';

import 'screens/app_shell.dart';
import 'screens/login_screen.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';

/// Root Material 3 application widget for Proniva.
class PronivaApp extends StatelessWidget {
  const PronivaApp({
    super.key,
    required this.appState,
    this.requireAuth = true,
  });

  final AppState appState;
  final bool requireAuth;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final textScale = appState.settings.largeTextEnabled ? 1.18 : 1.0;
        final highContrast = appState.settings.highContrastEnabled;
        final showShell = !requireAuth || appState.isAuthenticatedOrGuest;

        return MaterialApp(
          title: 'Proniva',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(highContrast: highContrast),
          darkTheme: AppTheme.dark(highContrast: highContrast),
          themeMode: appState.settings.themeMode,
          builder: (context, child) {
            final mediaQuery = MediaQuery.of(context);
            return MediaQuery(
              data: mediaQuery.copyWith(
                textScaler: TextScaler.linear(textScale),
              ),
              child: child ?? const SizedBox.shrink(),
            );
          },
          home: showShell
              ? AppShell(appState: appState)
              : LoginScreen(appState: appState),
        );
      },
    );
  }
}
