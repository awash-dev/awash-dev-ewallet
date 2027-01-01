import 'package:material_ui/material_ui.dart';

/// A modern page transition: a short fade plus a small slide in from the
/// right (or bottom for dialogs). Use it instead of [MaterialPageRoute] for
/// consistent open/close animations across the app.
class WalletPageRoute<T> extends PageRouteBuilder<T> {
  WalletPageRoute({
    required WidgetBuilder builder,
    super.fullscreenDialog = false,
    super.settings,
  }) : super(
          transitionDuration: const Duration(milliseconds: 280),
          reverseTransitionDuration: const Duration(milliseconds: 220),
          pageBuilder: (context, animation, secondaryAnimation) =>
              builder(context),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            final curve = CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
              reverseCurve: Curves.easeInCubic,
            );
            final offsetTween = Tween<Offset>(
              begin: fullscreenDialog
                  ? const Offset(0, 0.06)
                  : const Offset(0.06, 0),
              end: Offset.zero,
            );
            return FadeTransition(
              opacity: curve,
              child: SlideTransition(
                position: offsetTween.animate(curve),
                child: child,
              ),
            );
          },
        );
}
