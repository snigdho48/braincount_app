import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

/// Durations paired with each custom transition (set via GetPage.transitionDuration).
class AppTransitionDurations {
  AppTransitionDurations._();
  static const Duration zoomFade = Duration(milliseconds: 250);
  static const Duration slideUpSheet = Duration(milliseconds: 260);
  static const Duration sharedAxis = Duration(milliseconds: 240);
}

Animation<double> _eased(Animation<double> a) =>
    CurvedAnimation(parent: a, curve: Curves.easeOutCubic, reverseCurve: Curves.easeInCubic);

/// Subtle scale (0.94 -> 1.0) + fade. For auth / splash / root entry routes.
class ZoomFadeTransition extends CustomTransition {
  ZoomFadeTransition();

  @override
  Widget buildTransition(
    BuildContext context,
    Curve? curve,
    Alignment? alignment,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final curved = _eased(animation);
    return FadeTransition(
      opacity: curved,
      child: ScaleTransition(
        scale: Tween<double>(begin: 0.94, end: 1.0).animate(curved),
        alignment: alignment ?? Alignment.center,
        child: child,
      ),
    );
  }
}

/// Incoming page glides up (Offset(0, 0.08) -> zero) + fade-in; outgoing page
/// scales down slightly (1.0 -> 0.98) and dims. For detail / form screens.
class SlideUpSheetTransition extends CustomTransition {
  SlideUpSheetTransition();

  @override
  Widget buildTransition(
    BuildContext context,
    Curve? curve,
    Alignment? alignment,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final curved = _eased(animation);
    final outgoing = _eased(secondaryAnimation);
    return FadeTransition(
      opacity: Tween<double>(begin: 1.0, end: 0.85).animate(outgoing),
      child: ScaleTransition(
        scale: Tween<double>(begin: 1.0, end: 0.98).animate(outgoing),
        child: FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero).animate(curved),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Incoming horizontal glide (Offset(0.06, 0) -> zero) + fade-in; outgoing page
/// drifts slightly left (Offset.zero -> Offset(-0.03, 0)). Default for general pushes.
class SharedAxisHorizontalTransition extends CustomTransition {
  SharedAxisHorizontalTransition();

  @override
  Widget buildTransition(
    BuildContext context,
    Curve? curve,
    Alignment? alignment,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final curved = _eased(animation);
    final outgoing = _eased(secondaryAnimation);
    return SlideTransition(
      position: Tween<Offset>(begin: Offset.zero, end: const Offset(-0.03, 0)).animate(outgoing),
      child: FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(begin: const Offset(0.06, 0), end: Offset.zero).animate(curved),
          child: child,
        ),
      ),
    );
  }
}
