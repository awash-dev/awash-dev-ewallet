import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'data/document_repository.dart';
import 'localization/app_strings.dart';
import 'screens/app_shell.dart';
import 'screens/splash_screen.dart';
import 'state/app_settings.dart';
import 'state/repository_scope.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Draw behind the status bar so the header color fills it.
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(statusBarColor: Colors.transparent),
  );
  final settings = AppSettings();
  final repository = DocumentRepository();
  await settings.load();
  await settings.refreshBiometricSupport();
  await repository.load();
  runApp(HafizatiApp(settings: settings, repository: repository));
}

class HafizatiApp extends StatefulWidget {
  const HafizatiApp({
    super.key,
    required this.settings,
    required this.repository,
    this.showSplash = true,
  });

  final AppSettings settings;
  final DocumentRepository repository;
  final bool showSplash;

  @override
  State<HafizatiApp> createState() => _HafizatiAppState();
}

class _HafizatiAppState extends State<HafizatiApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.settings.addListener(_onSettingsChanged);
  }

  @override
  void didChangePlatformBrightness() {
    super.didChangePlatformBrightness();
    // System theme changed: update the cached brightness and rebuild.
    widget.settings.updateSystemBrightness(
      WidgetsBinding.instance.platformDispatcher.platformBrightness,
    );
  }

  void _onSettingsChanged() {
    if (!mounted) return;
    setState(() {});
  }

  @override
  void dispose() {
    widget.settings.removeListener(_onSettingsChanged);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppSettingsScope(
      settings: widget.settings,
      child: RepositoryScope(
        repository: widget.repository,
        child: ListenableBuilder(
          listenable: widget.settings,
          builder: (context, _) {
            final s = widget.settings.isRtl ? AppStrings.ar : AppStrings.en;
            return MaterialApp(
              title: s.appTitle,
              debugShowCheckedModeBanner: false,
              theme: buildWalletTheme(isDark: false),
              darkTheme: buildWalletTheme(isDark: true),
              themeMode: widget.settings.themeMode,
              locale: widget.settings.locale,
              supportedLocales: const [Locale('ar'), Locale('en')],
              localizationsDelegates: GlobalMaterialLocalizations.delegates,
              builder: (context, child) {
                final theme = Theme.of(context);
                final isDark = theme.brightness == Brightness.dark;
                final surface = theme.colorScheme.surface;
                return AnnotatedRegion<SystemUiOverlayStyle>(
                  value: SystemUiOverlayStyle(
                    statusBarColor: Colors.transparent,
                    statusBarIconBrightness: isDark
                        ? Brightness.light
                        : Brightness.dark,
                    statusBarBrightness: theme.brightness,
                    systemNavigationBarColor: surface,
                    systemNavigationBarDividerColor: Colors.transparent,
                    systemNavigationBarContrastEnforced: false,
                    systemNavigationBarIconBrightness: isDark
                        ? Brightness.light
                        : Brightness.dark,
                  ),
                  child: Directionality(
                    textDirection: widget.settings.isRtl
                        ? TextDirection.rtl
                        : TextDirection.ltr,
                    child: child ?? const SizedBox.shrink(),
                  ),
                );
              },
              home: _RootGate(showSplash: widget.showSplash),
            );
          },
        ),
      ),
    );
  }
}

/// Shows the splash for about two seconds, then the wallet (or the lock
/// screen when the biometric lock is on).
class _RootGate extends StatefulWidget {
  const _RootGate({required this.showSplash});

  final bool showSplash;

  @override
  State<_RootGate> createState() => _RootGateState();
}

/// The lock prompt runs at start. After one success the app stays unlocked
/// while it runs in the background, so returning to it does not ask again.
/// A fresh start (open after the app was closed) asks again.
class _RootGateState extends State<_RootGate> {
  static const _splashDuration = Duration(seconds: 5);

  late bool _splashDone = !widget.showSplash;
  bool _unlocked = false;
  bool _prompting = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    if (!_splashDone) {
      _timer = Timer(_splashDuration, _finishSplash);
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) => _tryUnlock());
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  bool get _needsLock {
    final settings = AppSettingsScope.of(context);
    return settings.biometric && settings.biometricSupported;
  }

  void _finishSplash() {
    if (!mounted) return;
    setState(() => _splashDone = true);
    _tryUnlock();
  }

  Future<void> _tryUnlock() async {
    if (!mounted || !_needsLock || _prompting || _unlocked) return;
    _prompting = true;
    final reason = AppStrings.of(context).biometricReason;
    final ok = await AppSettingsScope.of(context).authenticate(reason);
    _prompting = false;
    if (mounted && ok) setState(() => _unlocked = true);
  }

  @override
  Widget build(BuildContext context) {
    Widget child;
    if (!_splashDone) {
      child = const SplashScreen(key: ValueKey('splash'));
    } else if (_needsLock && !_unlocked) {
      child = _LockScreen(key: const ValueKey('lock'), onUnlock: _tryUnlock);
    } else {
      child = const AppShell(key: ValueKey('shell'));
    }
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 450),
      child: child,
    );
  }
}

class _LockScreen extends StatelessWidget {
  const _LockScreen({super.key, required this.onUnlock});

  final VoidCallback onUnlock;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final c = WalletColors.of(context);
    return Scaffold(
      backgroundColor: c.surface,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppMetrics.gutterXl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: c.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(AppMetrics.radiusXl),
                  ),
                  child: Icon(Icons.fingerprint, size: 36, color: c.primary),
                ),
                const SizedBox(height: AppMetrics.gutterLg),
                Text(
                  s.lockedTitle,
                  style: AppText.headlineMedium.copyWith(color: c.onSurface),
                ),
                const SizedBox(height: AppMetrics.gutterSm),
                Text(
                  s.lockedDesc,
                  textAlign: TextAlign.center,
                  style: AppText.bodyMedium.copyWith(color: c.onSurfaceVariant),
                ),
                const SizedBox(height: AppMetrics.gutterXl),
                Material(
                  color: c.primary,
                  borderRadius: BorderRadius.circular(AppMetrics.radiusFull),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(AppMetrics.radiusFull),
                    onTap: onUnlock,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppMetrics.gutterXl,
                        vertical: AppMetrics.gutterMd,
                      ),
                      child: Text(
                        s.unlock,
                        style: AppText.labelLarge.copyWith(color: c.onPrimary),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
