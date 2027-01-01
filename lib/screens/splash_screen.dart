import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// In-app splash shown for about five seconds before the wallet opens.
/// Follows the active light/dark theme.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final c = WalletColors.of(context);
    return Scaffold(
      backgroundColor: isDark ? c.surface : const Color(0xFFF9F9F9),
      body: SafeArea(
        child: Center(
          child: isDark
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.asset(
                      'assets/images/icon_foreground.png',
                      width: 200,
                      height: 200,
                      fit: BoxFit.contain,
                    ),
                    const SizedBox(height: AppMetrics.gutterLg),
                    Text(
                      'Awash Dev eWallet',
                      style: AppText.headlineLarge.copyWith(color: c.onSurface),
                    ),
                  ],
                )
              : Image.asset('assets/images/splash.png', fit: BoxFit.contain),
        ),
      ),
    );
  }
}
